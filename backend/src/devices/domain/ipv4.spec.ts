import { isGatewayValid, isHostInNetwork, isNetmask } from './ipv4.js';

describe('IPv4 network rules', () => {
  it('accepts only contiguous netmasks', () => {
    for (const mask of [
      '255.255.255.0',
      '255.255.0.0',
      '255.255.255.252',
      '255.0.0.0',
    ]) {
      expect(isNetmask(mask)).toBe(true);
    }
    for (const mask of [
      '255.0.255.0',
      '255.255.255.1',
      '0.255.255.255',
      '192.168.1.1',
      '255.255.255',
      '255.255.255.256',
    ]) {
      expect(isNetmask(mask)).toBe(false);
    }
  });

  it('refuses masks wider than /8, /0 included: no device network spans that', () => {
    for (const mask of ['0.0.0.0', '128.0.0.0', '254.0.0.0']) {
      expect(isNetmask(mask)).toBe(false);
    }
  });

  it('a gateway is a host of the network it defines with its netmask', () => {
    expect(isGatewayValid('192.168.1.1', '255.255.255.0')).toBe(true);
    expect(isGatewayValid('10.0.0.254', '255.255.255.0')).toBe(true);
    // Network and broadcast addresses.
    expect(isGatewayValid('192.168.1.0', '255.255.255.0')).toBe(false);
    expect(isGatewayValid('192.168.1.255', '255.255.255.0')).toBe(false);
    // No host addresses at all.
    expect(isGatewayValid('192.168.1.1', '255.255.255.255')).toBe(false);
    expect(isGatewayValid('192.168.1.1', '255.255.255.254')).toBe(false);
    // Not a mask, or not an address.
    expect(isGatewayValid('192.168.1.1', '255.0.255.0')).toBe(false);
    expect(isGatewayValid('192.168.1', '255.255.255.0')).toBe(false);
  });

  it("a device's IP is a host of its network other than the gateway", () => {
    const network = { netmask: '255.255.255.0', gateway: '192.168.1.1' };

    expect(isHostInNetwork('192.168.1.10', network)).toBe(true);
    expect(isHostInNetwork('192.168.1.254', network)).toBe(true);
    expect(isHostInNetwork('192.168.2.10', network)).toBe(false);
    expect(isHostInNetwork('192.168.1.0', network)).toBe(false);
    expect(isHostInNetwork('192.168.1.255', network)).toBe(false);
    expect(isHostInNetwork('192.168.1.1', network)).toBe(false);
  });
});
