import type { OpeningReply } from '../../domain/opening-reply.js';

/**
 * Hands a controller's reply to a remote opening to the request waiting for it. The request
 * and the controller's reply may land on different API instances (the reply comes over MQTT,
 * to whichever instance the broker delivers it), so the reply travels through this port.
 */
export abstract class PendingOpenings {
  /**
   * Waits for the reply to an opening, from any API instance. Call it before sending the
   * command, or a quick reply could arrive before anyone listens for it.
   */
  abstract waitFor(
    eventId: string,
    timeoutMs: number,
  ): Promise<OpeningReply | 'timeout'>;

  /**
   * Delivers a reply to whoever waits for it; a reply nobody waits for is dropped. Never
   * throws: it's called from MQTT handlers, and a lost reply only means the wait times out.
   */
  abstract resolve(eventId: string, reply: OpeningReply): Promise<void>;
}
