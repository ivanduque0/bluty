import { describe, expect, it } from 'vitest';
import {
  ALL_ACCESS_EVENTS,
  ALL_STATUS,
  controllerIdOf,
  controllerTopics,
  topicMatches,
} from './topics.js';

describe('MQTT topics', () => {
  it("builds a controller's topics under its id", () => {
    expect(controllerTopics('c1')).toEqual({
      openCommand: 'bluty/c1/cmd/open',
      configCommand: 'bluty/c1/cmd/config',
      accessEvents: 'bluty/c1/events/access',
      status: 'bluty/c1/status',
    });
  });

  it("subscribes to every controller's events and status", () => {
    expect(ALL_ACCESS_EVENTS).toBe('bluty/+/events/access');
    expect(ALL_STATUS).toBe('bluty/+/status');
  });

  it('reads the controller id from a topic', () => {
    expect(controllerIdOf('bluty/c1/status')).toBe('c1');
    expect(controllerIdOf('bluty/c1/events/access')).toBe('c1');
  });

  it('returns null for topics outside a controller', () => {
    expect(controllerIdOf('other/c1/status')).toBeNull();
    expect(controllerIdOf('bluty')).toBeNull();
    expect(controllerIdOf('bluty//status')).toBeNull();
  });
});

describe('topicMatches', () => {
  it.each([
    ['bluty/+/status', 'bluty/c1/status', true],
    ['bluty/+/status', 'bluty/c1/status/x', false],
    ['bluty/+/status', 'bluty/status', false],
    ['bluty/+/events/#', 'bluty/c1/events/access', true],
    ['bluty/+/events/#', 'bluty/c1/events', true],
    ['bluty/#', 'bluty/c1/cmd/open', true],
    ['bluty/c1/status', 'bluty/c1/status', true],
    ['bluty/c1/status', 'bluty/c2/status', false],
  ])('%s matches %s: %s', (filter, topic, expected) => {
    expect(topicMatches(filter, topic)).toBe(expected);
  });
});
