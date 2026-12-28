import { eq } from "drizzle-orm";
import type { FastifyPluginAsync } from "fastify";
import { z } from "zod";
import { mobileReleases } from "../db/schema.js";

export const releaseParams = z.object({ platform: z.enum(["android", "ios"]) });

export function publicMobileRelease(row: typeof mobileReleases.$inferSelect) {
  return { platform: row.platform, version: row.version, build_number: row.buildNumber, app_store_url: row.appStoreUrl };
}

export const mobileReleasesPlugin: FastifyPluginAsync = async (app) => {
  app.get("/mobile-releases/:platform", { config: { public: true } }, async (request) => {
    const { platform } = releaseParams.parse(request.params);
    const [row] = await app.db.select().from(mobileReleases).where(eq(mobileReleases.platform, platform));
    return { release: row ? publicMobileRelease(row) : null };
  });
};
