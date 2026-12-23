"""The devices of a contract, as the list shows them."""

from dataclasses import dataclass

CONTROLLER = "controller"
ACTUATOR = "actuator"


@dataclass(frozen=True)
class Device:
    kind: str
    id: str
    contract_id: str
    name: str
    ip: str
    network: str | None
    links: int
    online: bool = False
    gate_type: str = "vehicle"

    @property
    def problem(self):
        """What the CMS still needs before it can be programmed, or None: `network` or `links`."""
        if self.network is None:
            return "network"
        return None if self.links else "links"


def load(api, contract_id):
    """The contract's controllers and actuators. An actuator goes by the name of its gate."""
    networks = {network["id"]: network["ssid"] for network in api.networks(contract_id)}
    gates = {gate["id"]: gate for gate in api.gates(contract_id)}
    driven_by = {}
    controllers = []
    for item in api.controllers(contract_id):
        links = [link["actuatorId"] for link in api.linked_actuators(contract_id, item["id"])]
        for actuator_id in links:
            driven_by[actuator_id] = driven_by.get(actuator_id, 0) + 1
        controllers.append(Device(CONTROLLER, item["id"], contract_id, item["name"], item["ipAddress"],
                                  networks.get(item["networkId"]), len(links), item["connectivity"] == "online"))
    actuators = []
    for item in api.actuators(contract_id):
        gate = gates.get(item["gateId"], {})
        actuators.append(Device(ACTUATOR, item["id"], contract_id, gate.get("name", item["ipAddress"]),
                                item["ipAddress"], networks.get(item["networkId"]), driven_by.get(item["id"], 0),
                                gate_type=gate.get("type", "vehicle")))
    return controllers, actuators
