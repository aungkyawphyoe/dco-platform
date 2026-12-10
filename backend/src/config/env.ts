import { z } from "zod";

export const databaseUrlSchema = z.string().default("postgres://dco:dco@localhost:5432/dco");

const schema = z.object({
  TRIP_GPS_ENABLED: z.enum(["off", "on"]).default("off"),
  APP_ENV: z.enum(["local", "dev", "stage", "prod"]).default("local"),
  AUTH_TRUST_PROXY_HOPS: z.coerce.number().int().min(0).max(3).default(0),
  AUTH_CODES_ENABLED: z.enum(["off", "on"]).default("off"),
  AUTH_RECOVERY_CODES_ENABLED: z.enum(["off", "on"]).optional(),
  AUTH_CODE_SECRET: z.string().min(32).optional(),
  GOOGLE_CLIENT_ID: z.string().optional(),
  GOOGLE_CLIENT_SECRET: z.string().optional(),
  APPLE_BUNDLE_ID: z.string().default("com.dco.dcoMobile"),
  APPLE_NATIVE_AUTH_ENABLED: z.enum(["off", "on"]).default("off"),
  APPLE_CREDENTIAL_KEY: z.string().regex(/^[a-fA-F0-9]{64}$/).optional(),
  APPLE_BILLING_ENABLED: z.enum(["off", "on"]).default("off"),
  APPLE_STORE_KEY: z.string().optional(),
  APPLE_STORE_KEY_ID: z.string().optional(),
  APPLE_STORE_ISSUER_ID: z.string().uuid().optional(),
  APPLE_STORE_ROOT_CERTIFICATES: z.string().optional(),
  APPLE_APP_ID: z.coerce.number().int().positive().optional(),
  APPLE_SANDBOX_USER_IDS: z.string().default(""),
  APPLE_CLIENT_ID: z.string().optional(),
  APPLE_TEAM_ID: z.string().optional(),
  APPLE_KEY_ID: z.string().optional(),
  APPLE_PRIVATE_KEY: z.string().optional(),
  PLAY_BILLING_ENABLED: z.enum(["off", "on"]).default("off"),
  PLAY_PACKAGE_NAME: z.string().default("com.dco.dco_mobile"),
  PLAY_SERVICE_ACCOUNT_JSON: z.string().optional(),
  PLAY_RTDN_AUDIENCE: z.string().url().optional(),
  PLAY_RTDN_SERVICE_ACCOUNT: z.string().email().optional(),
  PORT: z.coerce.number().default(8080),
  DATABASE_URL: databaseUrlSchema,
  DB_MIGRATE_ON_START: z.enum(["on", "off"]).default("on"),
  JWT_ACCESS_SECRET: z.string().min(16),
  JWT_REFRESH_SECRET: z.string().min(16),
  JWT_ACCESS_TTL: z.string().default("15m"),
  JWT_REFRESH_TTL: z.string().default("2160h"),
  JWT_OWNER_AUD: z.string().default("dco-owner"),
  JWT_FLEET_AUD: z.string().default("dco-fleet"),
  JWT_WORKSHOP_AUD: z.string().default("dco-workshop"),
  JWT_ADMIN_AUD: z.string().default("dco-admin"),
  BOOTSTRAP_ADMIN_EMAIL: z.string().email().optional(),
  BOOTSTRAP_ADMIN_PASSWORD: z.string().optional(),
  MAIL_PROVIDER: z.enum(["stdout", "acs"]).default("stdout"),
  EMAIL_VERIFICATION: z.enum(["off", "on"]).default("off"),
  REMINDER_EMAIL_SCAN_MINUTES: z.coerce.number().int().min(0).max(1440).default(15),
  MAIL_API_KEY: z.string().optional(),
  MAIL_FROM: z.string().default("noreply@localhost"),
  ACS_ENDPOINT: z.string().optional(),
  MEDIA_DRIVER: z.enum(["local", "azure_blob"]).default("local"),
  MEDIA_LOCAL_DIR: z.string().default("var/media"),
  MEDIA_SIGNING_KEY: z.string().min(8),
  AZURE_STORAGE_CONNECTION_STRING: z.string().optional(),
  AZURE_BLOB_CONTAINER: z.string().default("dco-media"),
  CORS_ORIGINS: z.string().default("http://localhost:3000,http://localhost:5173"),
  OPENAPI_SPEC_PATH: z.string().optional(),
  PUBLIC_API_URL: z.string().default("http://localhost:8080/v1"),
  LICENSE_KID: z.string().default("lic-2026-10"),
  LICENSE_ED25519_KEY: z.string().optional(),
  LICENSE_TTL_DAYS: z.coerce.number().int().positive().default(30),
});

export type Env = z.infer<typeof schema>;

export function loadEnv(source: NodeJS.ProcessEnv = process.env): Env {
  const parsed = schema.safeParse(source);
  if (!parsed.success) {
    throw new Error(`Invalid environment: ${parsed.error.message}`);
  }
  const env = parsed.data;
  // Azure supplies the app name even if a deployment drops the revision's environment settings.
  if (source.CONTAINER_APP_NAME === "dco-api-24739") {
    if (!env.GOOGLE_CLIENT_ID?.trim()) throw new Error("Production API requires GOOGLE_CLIENT_ID");
    if (!env.GOOGLE_CLIENT_SECRET?.trim()) throw new Error("Production API requires GOOGLE_CLIENT_SECRET");
    if (env.PUBLIC_API_URL.replace(/\/$/, "") !== "https://api.autoxmm.com/v1") {
      throw new Error("Production API requires PUBLIC_API_URL=https://api.autoxmm.com/v1");
    }
  }
  if ((env.AUTH_CODES_ENABLED === "on" || env.AUTH_RECOVERY_CODES_ENABLED === "on") && !env.AUTH_CODE_SECRET) {
    throw new Error("AUTH_CODE_SECRET is required when email verification or password recovery codes are enabled");
  }
  if (new Set([env.JWT_OWNER_AUD, env.JWT_FLEET_AUD, env.JWT_WORKSHOP_AUD, env.JWT_ADMIN_AUD]).size !== 4) {
    throw new Error("JWT audiences must be distinct for each client surface");
  }
  if (env.APP_ENV === "prod") {
    if (env.JWT_ACCESS_SECRET.length < 32 || env.JWT_REFRESH_SECRET.length < 32 || env.JWT_ACCESS_SECRET === env.JWT_REFRESH_SECRET) {
      throw new Error("Production requires distinct JWT secrets of at least 32 characters");
    }
    if (env.MEDIA_SIGNING_KEY.length < 32) throw new Error("Production requires a media signing key of at least 32 characters");
    if (new URL(env.PUBLIC_API_URL).protocol !== "https:") throw new Error("Production PUBLIC_API_URL must use HTTPS");
    if (env.MAIL_PROVIDER === "stdout") console.warn("WARNING: Production mail logs authentication messages to stdout; configure ACS for production");
    for (const origin of env.CORS_ORIGINS.split(",").map(value => value.trim()).filter(Boolean)) {
      const url = new URL(origin);
      if (url.protocol !== "https:" || url.origin !== origin) throw new Error("Production CORS origins must be exact HTTPS origins");
    }
  }
  return env;
}
