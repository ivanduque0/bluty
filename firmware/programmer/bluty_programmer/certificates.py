"""A controller's client certificate for the broker (ADR-0002), as `docker/mosquitto/certs.sh client <id>` makes it.

Here in Python so it needs neither a shell nor openssl, which Windows doesn't have.
"""

import datetime
import os
import re

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.x509.oid import ExtendedKeyUsageOID, NameOID

DAYS = 825
# It becomes the MQTT username and part of a file's name.
COMMON_NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9-]*")
RESERVED = ("ca", "broker")  # certs.sh's own files


def create(ca_cert, ca_key, cert, key, common_name):
    """Writes `cert` and `key`, signed by the CA. Raises OSError, ValueError or TypeError, and then leaves neither."""
    if not COMMON_NAME.fullmatch(common_name) or common_name.lower() in RESERVED:
        raise ValueError(f"not a controller id: {common_name!r}")
    issuer = x509.load_pem_x509_certificate(ca_cert.read_bytes())
    signer = serialization.load_pem_private_key(ca_key.read_bytes(), password=None)
    if signer.public_key() != issuer.public_key():
        raise ValueError("ca.key isn't the key of ca.crt")

    own = ec.generate_private_key(ec.SECP256R1())
    now = datetime.datetime.now(datetime.timezone.utc)
    usage = dict.fromkeys(("content_commitment", "key_encipherment", "data_encipherment", "key_agreement",
                           "key_cert_sign", "crl_sign", "encipher_only", "decipher_only"), False)
    signed = (
        x509.CertificateBuilder()
        .subject_name(x509.Name([x509.NameAttribute(NameOID.ORGANIZATION_NAME, "bluty"),
                                 x509.NameAttribute(NameOID.COMMON_NAME, common_name)]))
        .issuer_name(issuer.subject)
        .public_key(own.public_key())
        .serial_number(x509.random_serial_number())
        .not_valid_before(now)
        .not_valid_after(now + datetime.timedelta(days=DAYS))
        .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=False)
        .add_extension(x509.KeyUsage(digital_signature=True, **usage), critical=True)
        .add_extension(x509.ExtendedKeyUsage([ExtendedKeyUsageOID.CLIENT_AUTH]), critical=False)
        .sign(signer, hashes.SHA256())
    )
    # One left without its certificate is no use, and would keep its own permissions.
    key.unlink(missing_ok=True)
    try:
        with os.fdopen(os.open(key, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "wb") as file:
            file.write(own.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                                         serialization.NoEncryption()))
        cert.write_bytes(signed.public_bytes(serialization.Encoding.PEM))
    except OSError:
        # Half of them would look finished.
        key.unlink(missing_ok=True)
        cert.unlink(missing_ok=True)
        raise
