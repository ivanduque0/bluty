/**
 * IPv4 arithmetic for device networks (ADR-0014): a device's static IP, its network's
 * netmask and gateway must describe one subnet the device can actually join.
 */

/** The address as an unsigned 32-bit number, or null when it isn't dotted IPv4. */
function toNumber(address: string): number | null {
  const parts = address.split('.');
  if (parts.length !== 4) return null;
  let value = 0;
  for (const part of parts) {
    if (!/^\d{1,3}$/.test(part) || Number(part) > 255) return null;
    value = value * 256 + Number(part);
  }
  return value;
}

/** Ones followed by zeros, e.g. 255.255.255.0; not 255.0.255.0. At least /8: wider masks
 * (0.0.0.0 among them) describe no device network. */
export function isNetmask(netmask: string): boolean {
  const mask = toNumber(netmask);
  if (mask === null || mask < 0xff000000) return false;
  const hostBits = ~mask >>> 0;
  // hostBits + 1 is a power of two only when the host part is all ones at the end.
  return (hostBits & (hostBits + 1)) === 0;
}

/** Network and broadcast addresses of the subnet `address` belongs to, or null. */
function subnetOf(address: string, netmask: string) {
  const ip = toNumber(address);
  const mask = toNumber(netmask);
  if (ip === null || mask === null || !isNetmask(netmask)) return null;
  const network = (ip & mask) >>> 0;
  const broadcast = (network | (~mask >>> 0)) >>> 0;
  return { ip, network, broadcast };
}

/** A host of the subnet it defines with the netmask: not its network or broadcast address. */
export function isGatewayValid(gateway: string, netmask: string): boolean {
  const subnet = subnetOf(gateway, netmask);
  return (
    subnet !== null &&
    subnet.ip !== subnet.network &&
    subnet.ip !== subnet.broadcast
  );
}

/**
 * `address` can be a device of the network: inside the gateway's subnet, not its network
 * or broadcast address, and not the gateway itself.
 */
export function isHostInNetwork(
  address: string,
  network: { netmask: string; gateway: string },
): boolean {
  const gateway = subnetOf(network.gateway, network.netmask);
  const ip = toNumber(address);
  if (gateway === null || ip === null) return false;
  const mask = toNumber(network.netmask)!;
  return (
    (ip & mask) >>> 0 === gateway.network &&
    ip !== gateway.network &&
    ip !== gateway.broadcast &&
    ip !== gateway.ip
  );
}
