#!/usr/bin/env sh
# Creates the local CA and the certificates for the MQTT broker's mutual TLS (ADR-0002).
# Everything goes to docker/mosquitto/certs/, which is never committed.
#
#   docker/mosquitto/certs.sh init          → CA, the broker's certificate and the backend's
#   docker/mosquitto/certs.sh client <cn>   → a client certificate; for a controller, the CN
#                                             is its controller id (the ACLs match on it)
#   docker/mosquitto/certs.sh broker <ip>…  → the broker's certificate again, also valid for
#                                             these IPs: a board reaches this computer by its
#                                             LAN IP (keeps the key; restart the broker after)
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

# sign_broker [<ip>…]: the broker's certificate for the names it is reached by (from the
# host, and from other Compose services) and these IPs.
sign_broker() {
  names="DNS:localhost,DNS:mosquitto,IP:127.0.0.1"
  for ip in "$@"; do names="$names,IP:$ip"; done
  sign broker mosquitto "basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature
extendedKeyUsage=serverAuth
subjectAltName=$names"
}

broker() {
  if [ -f "$DIR/broker.crt" ]; then echo "broker: already exists"; return; fi
  new_key "$DIR/broker.key"
  sign_broker
  # The broker runs as its own user in the container, so it must be able to read its key
  # from the bind mount. Fine for a local broker; a real one keeps it private.
  chmod 644 "$DIR/broker.key"
  echo "broker: created"
}

# Four numbers from 0 to 255, without leading zeros.
is_ipv4() {
  case "$1" in *[!0-9.]* | .* | *. | *..*) return 1 ;; esac
  # shellcheck disable=SC2086 # split on the dots on purpose
  set -- $(printf '%s' "$1" | tr . ' ')
  [ "$#" -eq 4 ] || return 1
  for part in "$@"; do
    case "$part" in 0?*) return 1 ;; esac
    [ "${#part}" -le 3 ] && [ "$part" -le 255 ] || return 1
  done
}

broker_ips() {
  [ "$#" -gt 0 ] || { echo "broker: give the IPs it's also reached by, e.g. $0 broker 192.168.1.50" >&2; exit 1; }
  for ip in "$@"; do is_ipv4 "$ip" || { echo "broker: $ip isn't an IPv4 address like 192.168.1.50" >&2; exit 1; }; done
  # A new certificate for the same key: the broker's config and the clients stay as they are.
  sign_broker "$@"
  echo "broker: signed again for localhost, mosquitto, 127.0.0.1 and $*; restart the broker"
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
    shift
    broker_ips "$@"
    ;;
  *)
    echo "Usage: $0 init | client <cn> | broker <ip>…" >&2
    exit 1
    ;;
esac
