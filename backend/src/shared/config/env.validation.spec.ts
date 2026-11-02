import { validateEnv } from './env.validation.js';

const valid = {
  DATABASE_URL: 'postgresql://bluty:bluty@localhost:5432/bluty',
  CMS_JWT_SECRET: 'x'.repeat(32),
  DEVICE_SECRETS_KEY: 'k'.repeat(43),
  APP_JWT_SECRET: 'y'.repeat(32),
};

describe('validateEnv', () => {
  it('accepts a valid environment and applies defaults', () => {
    const env = validateEnv(valid);

    expect(env.NODE_ENV).toBe('development');
    expect(env.PORT).toBe(3000);
    expect(env.CMS_ACCESS_TOKEN_TTL_SECONDS).toBe(900);
    expect(env.CMS_REFRESH_TOKEN_TTL_DAYS).toBe(30);
  });

  it('converts numeric strings from .env files', () => {
    const env = validateEnv({
      ...valid,
      PORT: '8080',
      CMS_ACCESS_TOKEN_TTL_SECONDS: '600',
    });

    expect(env.PORT).toBe(8080);
    expect(env.CMS_ACCESS_TOKEN_TTL_SECONDS).toBe(600);
  });

  it('parses API_DOCS_ENABLED as a boolean and leaves it unset by default', () => {
    expect(validateEnv(valid).API_DOCS_ENABLED).toBeUndefined();
    expect(
      validateEnv({ ...valid, API_DOCS_ENABLED: 'true' }).API_DOCS_ENABLED,
    ).toBe(true);
    expect(() => validateEnv({ ...valid, API_DOCS_ENABLED: 'yes' })).toThrow(
      /API_DOCS_ENABLED/,
    );
  });

  it('rejects an unknown NODE_ENV', () => {
    expect(() => validateEnv({ ...valid, NODE_ENV: 'staging' })).toThrow(
      /NODE_ENV/,
    );
  });

  it('rejects a missing database URL', () => {
    expect(() => validateEnv({ ...valid, DATABASE_URL: undefined })).toThrow(
      /DATABASE_URL/,
    );
  });

  it('rejects a short JWT secret', () => {
    expect(() => validateEnv({ ...valid, CMS_JWT_SECRET: 'short' })).toThrow(
      /CMS_JWT_SECRET/,
    );
  });

  it("rejects the same secret for the app's tokens and the CMS's", () => {
    expect(() =>
      validateEnv({ ...valid, APP_JWT_SECRET: valid.CMS_JWT_SECRET }),
    ).toThrow(/APP_JWT_SECRET must differ from CMS_JWT_SECRET/);
  });

  it('rejects access tokens shorter than a minute', () => {
    expect(() =>
      validateEnv({ ...valid, CMS_ACCESS_TOKEN_TTL_SECONDS: '10' }),
    ).toThrow(/CMS_ACCESS_TOKEN_TTL_SECONDS/);
  });

  describe('MQTT', () => {
    const mqtt = {
      MQTT_URL: 'mqtts://localhost:8883',
      MQTT_CA_FILE: 'certs/ca.crt',
      MQTT_CERT_FILE: 'certs/bluty-backend.crt',
      MQTT_KEY_FILE: 'certs/bluty-backend.key',
    };

    it('is off when MQTT_URL is unset', () => {
      const env = validateEnv(valid);

      expect(env.MQTT_URL).toBeUndefined();
      expect(env.MQTT_CLIENT_ID).toBe('bluty-backend');
    });

    it('is off when MQTT_URL is empty, as left blank in a .env file', () => {
      const env = validateEnv({
        ...valid,
        MQTT_URL: '',
        MQTT_CA_FILE: '',
        MQTT_CERT_FILE: '',
        MQTT_KEY_FILE: '',
      });

      expect(env.MQTT_URL).toBeUndefined();
    });

    it('accepts a TLS broker with the three certificate files', () => {
      const env = validateEnv({ ...valid, ...mqtt });

      expect(env.MQTT_URL).toBe('mqtts://localhost:8883');
      expect(env.MQTT_KEY_FILE).toBe('certs/bluty-backend.key');
    });

    it('rejects a broker without TLS', () => {
      expect(() =>
        validateEnv({ ...valid, ...mqtt, MQTT_URL: 'mqtt://localhost:1883' }),
      ).toThrow(/MQTT_URL/);
    });

    it.each(['MQTT_CA_FILE', 'MQTT_CERT_FILE', 'MQTT_KEY_FILE'])(
      'requires %s when MQTT_URL is set',
      (name) => {
        expect(() =>
          validateEnv({ ...valid, ...mqtt, [name]: undefined }),
        ).toThrow(new RegExp(name));
      },
    );
  });

  describe('Redis', () => {
    it('is off when REDIS_URL is unset', () => {
      expect(validateEnv(valid).REDIS_URL).toBeUndefined();
    });

    it('is off when REDIS_URL is empty, as left blank in a .env file', () => {
      expect(
        validateEnv({ ...valid, REDIS_URL: '' }).REDIS_URL,
      ).toBeUndefined();
    });

    it.each([
      'redis://localhost:6379',
      'rediss://user:pass@cache.example:6380/0',
    ])('accepts %s', (url) => {
      expect(validateEnv({ ...valid, REDIS_URL: url }).REDIS_URL).toBe(url);
    });

    it("rejects a URL that isn't Redis", () => {
      expect(() =>
        validateEnv({ ...valid, REDIS_URL: 'http://localhost:6379' }),
      ).toThrow(/REDIS_URL/);
    });
  });
});
