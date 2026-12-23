"""The NVS image with a device's data, built by that board's own tools/provision.py, and the controller's certificate."""

import contextlib
import importlib.util
import io
import json
from pathlib import Path

from . import certificates
from .devices import CONTROLLER
from .i18n import t
from .settings import FIRMWARE


class ProvisioningError(Exception):
    pass


def _script(kind):
    path = FIRMWARE / kind / "tools" / "provision.py"
    spec = importlib.util.spec_from_file_location(f"bluty_provision_{kind}", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def build_image(kind, data, output, options=()):
    """Writes the image to `output`. The data goes through stdin, as from the CMS's "Copy data"."""
    errors = io.StringIO()
    with contextlib.redirect_stderr(errors):
        try:
            code = _script(kind).main(["--output", str(output), *options], stdin=io.StringIO(json.dumps(data)))
        except SystemExit as error:
            code = error.code
    if code:
        lines = errors.getvalue().strip().splitlines() or [t("app.noDetail")]
        raise ProvisioningError(t("provisioning.dataFailed", detail=lines[-1].removeprefix("provision.py: error: ")))


def relay_options(pulse_ms, active_low):
    return [f"--pulse-ms={pulse_ms}"] + ([] if active_low else ["--relay-active-high"])


def certificate_files(folder, controller_id):
    folder = Path(folder).expanduser()
    return folder / "ca.crt", folder / f"{controller_id}.crt", folder / f"{controller_id}.key"


def certificate_status(folder, controller_id):
    """`ready`, `create` (it can be made here) or `missing`."""
    ca, cert, key = certificate_files(folder, controller_id)
    if all(path.is_file() for path in (ca, cert, key)):
        return "ready"
    # Only the CA's key can sign. A certificate already there without its key has to be sorted out by hand.
    return "create" if ca.is_file() and (ca.parent / "ca.key").is_file() and not cert.exists() else "missing"


def ensure_certificate(folder, controller_id):
    status = certificate_status(folder, controller_id)
    if status == "missing":
        raise ProvisioningError(t("provisioning.noCertificate", folder=folder))
    if status == "create":
        ca, cert, key = certificate_files(folder, controller_id)
        try:
            certificates.create(ca, ca.parent / "ca.key", cert, key, controller_id)
        except (OSError, ValueError, TypeError) as error:
            raise ProvisioningError(t("provisioning.certificateFailed", detail=error)) from error


def mqtt_options(broker, folder, controller_id):
    ca, cert, key = certificate_files(folder, controller_id)
    return [f"--broker={broker}", f"--ca={ca}", f"--cert={cert}", f"--key={key}"]


def needs_mqtt(kind, data):
    """From the data just read, not from the list: the CMS may have changed it meanwhile."""
    return kind == CONTROLLER and data.get("connectivity") == "online"
