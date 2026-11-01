/**
 * MQTT topics shared with the controllers' firmware (docs/architecture.md §6). A
 * controller's id is also its certificate's CN, so the broker's ACLs keep each controller
 * under its own `bluty/{id}/`.
 */
const ROOT = 'bluty';

export interface ControllerTopics {
  /** backend → controller */
  openCommand: string;
  /** backend → controller */
  configCommand: string;
  /** controller → backend */
  accessEvents: string;
  /** controller → backend: heartbeats and its Last Will */
  status: string;
}

export function controllerTopics(controllerId: string): ControllerTopics {
  const base = `${ROOT}/${controllerId}`;
  return {
    openCommand: `${base}/cmd/open`,
    configCommand: `${base}/cmd/config`,
    accessEvents: `${base}/events/access`,
    status: `${base}/status`,
  };
}

/** Filters the backend subscribes to, for every controller. */
export const ALL_ACCESS_EVENTS = `${ROOT}/+/events/access`;
export const ALL_STATUS = `${ROOT}/+/status`;

/** The controller a topic under `bluty/{id}/…` belongs to, or null. */
export function controllerIdOf(topic: string): string | null {
  const [root, id] = topic.split('/');
  return root === ROOT && id ? id : null;
}

/** Whether a topic matches a subscription filter with the MQTT `+` and `#` wildcards. */
export function topicMatches(filter: string, topic: string): boolean {
  const filterLevels = filter.split('/');
  const topicLevels = topic.split('/');
  for (let i = 0; i < filterLevels.length; i++) {
    // "#" also matches its parent level: "a/#" matches "a".
    if (filterLevels[i] === '#') return true;
    if (i >= topicLevels.length) return false;
    if (filterLevels[i] !== '+' && filterLevels[i] !== topicLevels[i]) {
      return false;
    }
  }
  return filterLevels.length === topicLevels.length;
}
