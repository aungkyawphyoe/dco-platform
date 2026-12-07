import { expect, it } from 'vitest';
import { loadEnv } from '../src/config/env.js';
const base = {
  APP_ENV: 'prod', JWT_ACCESS_SECRET: 'a'.repeat(32), JWT_REFRESH_SECRET: 'b'.repeat(32),
  MEDIA_SIGNING_KEY: 'c'.repeat(32), PUBLIC_API_URL: 'https://api.example.com/v1',
  MAIL_PROVIDER: 'acs', CORS_ORIGINS: 'https://admin.example.com,https://fleet.example.com',
};
it('rejects unsafe production configuration without including secret values in errors', () => {
  expect(loadEnv(base).APP_ENV).toBe('prod');
  for (const change of [
    { JWT_ACCESS_SECRET: 'short-secret-value' }, { JWT_REFRESH_SECRET: base.JWT_ACCESS_SECRET },
    { PUBLIC_API_URL: 'http://api.example.com/v1' },
    { CORS_ORIGINS: '*' }, { CORS_ORIGINS: 'https://admin.example.com/path' },
    { JWT_ADMIN_AUD: 'dco-owner' }, { MEDIA_SIGNING_KEY: 'short-key' },
  ]) expect(() => loadEnv({ ...base, ...change })).toThrow();
});

const productionApi = {
  ...base,
  CONTAINER_APP_NAME: 'dco-api-24739',
  PUBLIC_API_URL: 'https://api.autoxmm.com/v1',
  GOOGLE_CLIENT_ID: 'google-oauth-client',
  GOOGLE_CLIENT_SECRET: 'google-oauth-secret',
};

it.each([
  ['GOOGLE_CLIENT_ID', undefined],
  ['GOOGLE_CLIENT_SECRET', ' '],
  ['PUBLIC_API_URL', 'https://placeholder.invalid/v1'],
] as const)('rejects production API startup with invalid %s', (key, value) => {
  expect(() => loadEnv({ ...productionApi, APP_ENV: undefined, [key]: value })).toThrow(key);
});

it('accepts restored Google settings on the production API', () => {
  expect(() => loadEnv(productionApi)).not.toThrow();
});
