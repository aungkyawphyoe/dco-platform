import { expect, it } from "vitest";
import { createTestApp, testEnv } from "./helpers.js";

it("publishes independent mobile releases and clears a withdrawn release", async () => {
  const { app, client } = await createTestApp();
  try {
    const admin = "/v1/admin/mobile-releases";
    const read = async (platform: string) =>
      (await app.inject({ method: "GET", url: `/v1/mobile-releases/${platform}` })).json();
    expect(await read("android")).toEqual({ release: null });
    expect((await app.inject({ method: "GET", url: admin })).statusCode).toBe(401);
    const login = await app.inject({
      method: "POST", url: "/v1/auth/login",
      payload: { email: testEnv.BOOTSTRAP_ADMIN_EMAIL, password: testEnv.BOOTSTRAP_ADMIN_PASSWORD },
    });
    const headers = { authorization: `Bearer ${login.json().access_token}` };
    const publish = (platform: string, payload: object) =>
      app.inject({ method: "PUT", url: `${admin}/${platform}`, headers, payload });
    const android = { version: "1.10.0", build_number: 23 };
    const ios = { version: "1.9.2", build_number: 3, app_store_url: "https://apps.apple.com/us/app/autox/id123456789" };
    expect((await publish("android", ios)).statusCode).toBe(422);
    for (const app_store_url of [
      "https://apps.apple.com.evil.com/app/id123",
      "https://user@apps.apple.com/app/id123",
      "https://apps.apple.com:123/app/id123",
      "https://apps.apple.com/account/subscriptions",
      "http://apps.apple.com/app/id123",
    ]) {
      expect((await publish("ios", { ...ios, app_store_url })).statusCode).toBe(422);
    }
    expect((await publish("other", android)).statusCode).toBe(422);
    expect((await publish("android", { ...android, build_number: 0 })).statusCode).toBe(422);
    expect((await publish("android", { ...android, version: "v1.1" })).statusCode).toBe(422);
    expect((await publish("android", { ...android, build_number: 22 })).statusCode).toBe(200);
    const androidRelease = { ...android, platform: "android", app_store_url: null };
    const iosRelease = { ...ios, platform: "ios" };
    expect((await publish("android", android)).json()).toEqual(androidRelease);
    expect((await publish("ios", ios)).json()).toEqual(iosRelease);
    expect((await app.inject({ method: "GET", url: admin, headers })).json())
      .toEqual({ items: [androidRelease, iosRelease] });
    expect(await read("android")).toEqual({ release: androidRelease });
    expect((await app.inject({ method: "DELETE", url: `${admin}/android`, headers })).statusCode).toBe(204);
    expect(await read("android")).toEqual({ release: null });
    expect(await read("ios")).toEqual({ release: iosRelease });
    expect((await publish("ios", { ...ios, app_store_url: null })).statusCode).toBe(200);
    expect(await read("ios")).toEqual({ release: { ...iosRelease, app_store_url: null } });
  } finally {
    await app.close();
    await client.close();
  }
});
