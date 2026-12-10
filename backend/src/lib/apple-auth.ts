import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";
import { importPKCS8, SignJWT } from "jose";
import type { Env } from "../config/env.js";
import { AppError } from "./errors.js";

export async function appleClientSecret(env: Env, client: string) {
  if (!env.APPLE_PRIVATE_KEY || !env.APPLE_KEY_ID || !env.APPLE_TEAM_ID) {
    throw new AppError(503, "provider_not_configured", "Apple sign-in is unavailable");
  }
  const key = await importPKCS8(env.APPLE_PRIVATE_KEY.replace(/\\n/g, "\n"), "ES256");
  return new SignJWT({}).setProtectedHeader({ alg: "ES256", kid: env.APPLE_KEY_ID })
    .setIssuer(env.APPLE_TEAM_ID).setSubject(client).setAudience("https://appleid.apple.com")
    .setIssuedAt().setExpirationTime("5m").sign(key);
}

function credentialKey(env: Env) {
  if (!env.APPLE_CREDENTIAL_KEY) throw new AppError(503, "provider_not_configured", "Apple sign-in is unavailable");
  return Buffer.from(env.APPLE_CREDENTIAL_KEY, "hex");
}

export function encryptAppleCredential(env: Env, token: string) {
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", credentialKey(env), iv);
  const ciphertext = Buffer.concat([cipher.update(token, "utf8"), cipher.final()]);
  return Buffer.concat([iv, cipher.getAuthTag(), ciphertext]).toString("base64");
}

export async function revokeAppleCredential(env: Env, encrypted: string) {
  const raw = Buffer.from(encrypted, "base64");
  const decipher = createDecipheriv("aes-256-gcm", credentialKey(env), raw.subarray(0, 12));
  decipher.setAuthTag(raw.subarray(12, 28));
  const token = Buffer.concat([decipher.update(raw.subarray(28)), decipher.final()]).toString("utf8");
  const client = env.APPLE_BUNDLE_ID;
  const response = await fetch("https://appleid.apple.com/auth/revoke", {
    method: "POST",
    signal: AbortSignal.timeout(15000),
    body: new URLSearchParams({
      client_id: client, client_secret: await appleClientSecret(env, client),
      token, token_type_hint: "refresh_token",
    }),
  });
  if (!response.ok) throw new Error("Apple revocation failed");
}
