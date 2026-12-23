#!/usr/bin/env sh
# Creates the local CA and the certificates for the MQTT broker's mutual TLS (ADR-0002).
# Everything goes to docker/mosquitto/certs/, which is never committed.
#
#   docker/mosquitto/certs.sh init          → CA, the broker's certificate and the backend's;
#                                             Docker Compose runs it before the broker
#   docker/mosquitto/certs.sh client <cn>   → a client certificate; for a controller, the CN
#                                             is its controller id (the ACLs match on it)
#   docker/mosquitto/certs.sh broker        → the broker's certificate again, with the same key
#                                             (restart the broker after)
#
# Existing files are kept, so running it again is safe. To renew one, delete its .crt and
# .key and run it again; to start over, delete the whole certs/ folder (every client then
# needs a new certificate).
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)/certs"
DAYS_CA=3650
DAYS_LEAF=825

mkdir -p "$DIR"

new_key() {
  openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$1" 2>/dev/null
}

# sign <name> <cn> <extensions>: a certificate for <name>.key signed by the CA.
sign() {
  ext="$(mktemp)"
  printf '%s\n' "$3" >"$ext"
  openssl req -new -key "$DIR/$1.key" -subj "/O=bluty/CN=$2" -out "$DIR/$1.csr"
  openssl x509 -req -in "$DIR/$1.csr" -CA "$DIR/ca.crt" -CAkey "$DIR/ca.key" \
    -CAcreateserial -days "$DAYS_LEAF" -sha256 -extfile "$ext" -out "$DIR/$1.crt" 2>/dev/null
  rm -f "$ext" "$DIR/$1.csr"
}

ca() {
  if [ -f "$DIR/ca.crt" ]; then echo "ca: already exists"; return; fi
  new_key "$DIR/ca.key"
  openssl req -x509 -new -key "$DIR/ca.key" -subj "/O=bluty/CN=bluty local CA" \
    -days "$DAYS_CA" -sha256 -addext "basicConstraints=critical,CA:TRUE" \
    -addext "keyUsage=critical,keyCertSign,cRLSign" -out "$DIR/ca.crt"
  echo "ca: created"
}

# sign_broker: the broker's certificate for the names it is reached by (from the host, and
# from other Compose services) and bluty-broker, the one the controllers check whatever its IP
# (BLUTY_BROKER_NAME in the firmware).
sign_broker() {
  sign broker mosquitto "basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature
extendedKeyUsage=serverAuth
subjectAltName=DNS:bluty-broker,DNS:localhost,DNS:mosquitto,IP:127.0.0.1"
}

broker() {
  if [ -f "$DIR/broker.crt" ]; then
    # One from before the controllers checked this name: the same key, so nothing else changes.
    if openssl x509 -in "$DIR/broker.crt" -noout -text | grep -q "DNS:bluty-broker"; then
      echo "broker: already exists"
    else
      sign_broker
      echo "broker: signed again with the name bluty-broker"
    fi
    return
  fi
  new_key "$DIR/broker.key"
  sign_broker
  # The broker runs as its own user in the container, so it must be able to read its key
  # from the bind mount. Fine for a local broker; a real one keeps it private.
  chmod 644 "$DIR/broker.key"
  echo "broker: created"
}

client() {
  # The CN becomes the MQTT username and is put into topics by the ACLs, so it can't
  # contain the topic separators or wildcards. "ca" and "broker" are this script's own files.
  case "$1" in
    '' | -* | *[!A-Za-z0-9-]* | ca | broker)
      echo "client: the CN may only contain letters, digits and '-', not start with '-', and not be 'ca' or 'broker'" >&2
      exit 1
      ;;
  esac
  if [ -f "$DIR/$1.crt" ]; then echo "client $1: already exists"; return; fi
  new_key "$DIR/$1.key"
  sign "$1" "$1" "basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature
extendedKeyUsage=clientAuth"
  echo "client $1: created"
}

case "${1:-}" in
  init)
    ca
    broker
    client bluty-backend
    # Like the broker's: the API container runs as its own non-root user.
    chmod 644 "$DIR/bluty-backend.key"
    ;;
  client)
    [ -f "$DIR/ca.crt" ] || { echo "Run '$0 init' first" >&2; exit 1; }
    client "${2:-}"
    ;;
  broker)
    [ -f "$DIR/broker.key" ] || { echo "Run '$0 init' first" >&2; exit 1; }
    # A new certificate for the same key: the broker's config and the clients stay as they are.
    sign_broker
    echo "broker: signed again; restart the broker"
    ;;
  *)
    echo "Usage: $0 init | client <cn> | broker" >&2
    exit 1
    ;;
esac
