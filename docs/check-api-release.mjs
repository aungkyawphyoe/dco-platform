// Read-only. Keep CLI output in memory and print only safe deployment metadata.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';

const subscription = 'ebd8a960-72c8-4898-af1b-c9881be9a4bc';
const target = ['-g', 'dco-rg', '-n', 'dco-api-24739'];
const registry = 'autoxacrebd8a960.azurecr.io/dco-api';
const [file, expectedImage, ...approved] = process.argv.slice(2);

function requireCheck(condition, reason) {
  if (!condition) {
    console.error('STOP:', reason);
    process.exit(1);
  }
}

function azure(command, query) {
  const result = execFileSync('az', [...command, '--only-show-errors', '--query', query, '-o', 'json'], {
    encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'],
  });
  return JSON.parse(result);
}

function revision(name) {
  const rev = azure(['containerapp', 'revision', 'show', ...target, '--revision', name],
    'properties.{active:active,health:healthState,running:runningState,weight:trafficWeight,containers:template.containers[].{name:name,image:image,env:env}}');
  requireCheck(rev.containers.length === 1 && rev.containers[0].name === 'dco-api-24739',
    'Unexpected container layout. Review the serving template in the portal.');
  const { image, env } = rev.containers[0];
  const settings = new Map(env.map(({ name, value, secretRef }) => [name, { value, secretRef }]));
  requireCheck(settings.size === env.length, 'Duplicate environment names.');
  return { ...rev, image, settings };
}

function check() {
  requireCheck(!file || expectedImage, 'Supply the baseline file and expected image together.');
  requireCheck(azure(['account', 'show'], 'id') === subscription, 'Wrong Azure subscription.');
  const app = azure(['containerapp', 'show', ...target],
    'properties.{latest:latestRevisionName,ready:latestReadyRevisionName,mode:configuration.activeRevisionsMode,secrets:configuration.secrets[].name}');
  const serving = azure(['containerapp', 'revision', 'list', ...target],
    '[?properties.active && properties.trafficWeight > `0`].name');
  requireCheck(app.mode === 'Single' && serving.length === 1, 'Review revision mode and traffic in the portal.');
  const [name] = serving;
  requireCheck(name === app.ready && name === app.latest,
    'Latest, ready and serving revisions differ. Inspect the serving revision in the portal.');
  const rev = revision(name);
  requireCheck(rev.active && rev.health === 'Healthy' && rev.running === 'Running' && rev.weight === 100,
    'The serving revision must be healthy, running and receiving 100% of traffic.');
  requireCheck(rev.image.startsWith(registry + '@') || rev.image.startsWith(registry + ':'),
    'Unexpected API registry or repository.');
  const settings = rev.settings;
  const value = key => settings.get(key)?.value;
  for (const [key, expected] of Object.entries({
    APP_ENV: 'prod', DB_MIGRATE_ON_START: 'off', PUBLIC_API_URL: 'https://api.autoxmm.com/v1',
  })) requireCheck(value(key) === expected, 'Unexpected setting ' + key);
  requireCheck(value('GOOGLE_CLIENT_ID')?.trim(), 'Missing Google client ID.');
  const keys = JSON.parse(readFileSync(new URL('../mobile/assets/license_keys.json', import.meta.url)));
  requireCheck(keys.some(key => key.kid === value('LICENSE_KID') && key.alg === 'EdDSA'),
    'License key ID is absent from the mobile keyring.');
  for (const [key, expected] of Object.entries({
    GOOGLE_CLIENT_SECRET: 'google-client-secret', LICENSE_ED25519_KEY: 'license-ed25519-key',
    DATABASE_URL: 'database-url-app-baseline', PLAY_SERVICE_ACCOUNT_JSON: 'play-service-account-json',
    JWT_ACCESS_SECRET: 'jwt-access-secret', JWT_REFRESH_SECRET: 'jwt-refresh-secret',
    MEDIA_SIGNING_KEY: 'media-signing-key', AZURE_STORAGE_CONNECTION_STRING: 'storage-connection-string',
    AUTH_CODE_SECRET: 'auth-code-secret', MAIL_API_KEY: 'mail-api-key',
    APPLE_PRIVATE_KEY: 'apple-private-key', APPLE_CREDENTIAL_KEY: 'apple-credential-key',
    APPLE_STORE_KEY: 'apple-store-key', APPLE_STORE_ROOT_CERTIFICATES: 'apple-store-roots',
  })) requireCheck(settings.get(key)?.secretRef === expected, 'Unexpected secret reference for ' + key);
  requireCheck(app.secrets.includes('database-url-baseline'), 'Missing migration secret.');
  for (const [key, item] of settings) {
    if (item.secretRef) requireCheck(app.secrets.includes(item.secretRef), 'Unresolved secret reference for ' + key);
  }
  if (file) {
    const before = JSON.parse(readFileSync(file, 'utf8'));
    requireCheck(rev.image === expectedImage, 'Expected image is not serving.');
    const source = revision(before.revision);
    requireCheck(source.image === before.image, 'Baseline revision or image changed.');
    for (const secret of before.secrets) requireCheck(app.secrets.includes(secret), 'Missing app secret ' + secret);
    const changed = [];
    for (const key of new Set([...source.settings.keys(), ...settings.keys()])) {
      requireCheck(settings.has(key), 'Removed environment setting ' + key);
      if (JSON.stringify(settings.get(key)) !== JSON.stringify(source.settings.get(key))) changed.push(key);
    }
    requireCheck(changed.sort().join(',') === approved.sort().join(','),
      'Unexpected configuration diff. Changed names: ' + (changed.join(', ') || 'none'));
  }
  console.log(JSON.stringify({
    revision: name, image: rev.image, traffic: rev.weight, licenseKid: value('LICENSE_KID'),
    environmentCount: settings.size, secrets: app.secrets.sort(),
  }, null, 2));
}

try {
  check();
} catch {
  console.error('STOP: Could not complete the read-only check. Verify CLI access, revision history and baseline file.');
  process.exitCode = 1;
}
