import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { EnvironmentVariables } from '../../config/env.validation.js';
import { MQTT_OPTIONS, MqttConnection } from './mqtt-connection.js';
import { mqttOptionsFromEnv } from './mqtt-options.js';

/** The API's MQTT connection, for the adapters of the features that talk to devices. */
@Global()
@Module({
  providers: [
    {
      provide: MQTT_OPTIONS,
      inject: [ConfigService],
      useFactory: (config: ConfigService<EnvironmentVariables, true>) =>
        mqttOptionsFromEnv({
          MQTT_URL: config.get('MQTT_URL', { infer: true }),
          MQTT_CA_FILE: config.get('MQTT_CA_FILE', { infer: true }),
          MQTT_CERT_FILE: config.get('MQTT_CERT_FILE', { infer: true }),
          MQTT_KEY_FILE: config.get('MQTT_KEY_FILE', { infer: true }),
          MQTT_CLIENT_ID: config.get('MQTT_CLIENT_ID', { infer: true }),
        }),
    },
    MqttConnection,
  ],
  exports: [MqttConnection],
})
export class MqttModule {}
