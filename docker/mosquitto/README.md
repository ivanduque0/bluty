# MQTT broker (local)

The link between the backend and the `online` controllers ([ADR-0002](../../docs/adr/0002-mqtt-for-device-communication.md)). Locally it's **Mosquitto 2** in Docker Compose; in the cloud it will be AWS IoT Core.

| | |
|---|---|
| Port | `8883`, MQTT over TLS only (no plain `1883`) |
| Authentication | Mutual TLS: each client (the backend, every controller) has its own certificate signed by the local CA; there are no passwords |
| Identity | The certificate's CN is the MQTT username: `bluty-backend` for the API, the **controller id** for a controller |
| Permissions | [`acl`](acl): a controller only reads `bluty/{its id}/cmd/#` and writes `bluty/{its id}/events/#` and `bluty/{its id}/status`; the backend writes every controller's commands and reads everything they report ([topics](../../docs/architecture.md#6-mqtt-topics-draft)) |
| Sessions | Persistent, in the `mosquitto-data` volume: QoS 1 messages for a disconnected controller are delivered when it reconnects |

## Certificates

[`certs.sh`](certs.sh) creates them with `openssl` (EC P-256) in `docker/mosquitto/certs/`, which is git-ignored:

```bash
docker/mosquitto/certs.sh init               # CA, the broker's certificate, the backend's
docker/mosquitto/certs.sh client <id>        # a controller's, with its controller id as CN
docker/mosquitto/certs.sh broker <ip>…       # the broker's again, also valid for these IPs
```

The broker won't start without them. Running the script again keeps what exists; to renew a certificate, delete its `.crt` and `.key` and run it again. Deleting the whole folder creates a new CA, and then every client needs a new certificate.

The broker's certificate is valid for `localhost`, `127.0.0.1` and `mosquitto` (its name inside Compose). A board reaches this computer by its IP on the local network, which TLS checks too: `certs.sh broker 192.168.1.50` signs the certificate again with that IP added (the same key, so nothing else changes; it replaces the IPs a previous run added), then restart the broker (`docker compose restart mosquitto`). If the computer's IP changes, run it again. The board gets the controller's certificate through `firmware/controller/tools/provision.py` ([firmware/FLASHING.md](../../firmware/FLASHING.md)). The API connects with the `MQTT_*` variables in `backend/.env` ([backend/README.md](../../backend/README.md#environment-variables)): to `mqtts://localhost:8883` from the host, or to `mqtts://mosquitto:8883` from its container, which gets the certificates mounted at `/certs`. The API's key is readable by everyone, like the broker's, because the API container runs as a non-root user. The CA's key stays on the machine that runs the script: whoever has it can create a certificate for any controller.

## Try it

With the broker running (`docker compose up -d mosquitto`) and a certificate for a controller `ctrl-a`, the image's own clients can subscribe as the backend and publish as the controller:

```bash
docker run --rm --network host -v "$PWD/docker/mosquitto/certs:/certs:ro" eclipse-mosquitto:2 \
  mosquitto_sub -h localhost -p 8883 --cafile /certs/ca.crt \
  --cert /certs/bluty-backend.crt --key /certs/bluty-backend.key -t 'bluty/+/status' -v

docker run --rm --network host -v "$PWD/docker/mosquitto/certs:/certs:ro" eclipse-mosquitto:2 \
  mosquitto_pub -h localhost -p 8883 --cafile /certs/ca.crt \
  --cert /certs/ctrl-a.crt --key /certs/ctrl-a.key -t bluty/ctrl-a/status -m '{"ok":true}' -q 1
```

Publishing to another controller's topic (`bluty/ctrl-b/status` with `ctrl-a`'s certificate) is dropped by the broker, and connecting without a certificate fails the TLS handshake.

## Known limits

- Mosquitto doesn't tie the MQTT client id to the certificate, so a controller could connect with another one's client id and take over its session: it still can't read or write that controller's topics, but the commands queued for it are lost. AWS IoT Core policies can bind the client id to the thing name; locally it's accepted.
- No certificate revocation: a lost controller certificate is valid until it expires (825 days), or until the CA is replaced.
