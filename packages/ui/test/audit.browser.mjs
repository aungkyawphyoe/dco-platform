// Run with NODE_PATH pointing to playwright-core and CHROME_PATH pointing to a local Chrome binary.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import test from "node:test";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const portal = join(root, "fleet-portal");
const dependencies = createRequire(join(portal, "package.json"));
const { chromium } = dependencies("playwright-core");
const { build } = createRequire(join(root, "backend/package.json"))("esbuild");
const postcss = dependencies("postcss");
const tailwind = dependencies("@tailwindcss/postcss");

async function render(page) {
  const css = join(portal, "src/app/globals.css");
  const styles = await postcss([tailwind({ base: portal })]).process(await readFile(css, "utf8"), { from: css });
  const bundle = await build({
    bundle: true, write: false, jsx: "automatic",
    nodePaths: [join(portal, "node_modules")],
    alias: { "@dco/ui": join(root, "packages/ui") },
    define: { "process.env.NODE_ENV": '"production"' },
    stdin: {
      loader: "tsx", resolveDir: dirname(css),
      contents: `
        import { createRoot } from "react-dom/client";
        import AuditPage from "./(fleet)/audit-log/page";
        import en from "../i18n/dictionaries/en.json";
        import my from "../i18n/dictionaries/my.json";
        const root = createRoot(document.querySelector("main"));
        window.requests = [];
        window.mount = (id, role = "org_admin", locale = "en") => {
          window.copy = (locale === "my" ? my : en).auditLog;
          window.session = { user: { id: "staff" }, org: { fleet_access: true, organization: { id, role, status: "active" } } };
          root.render(<AuditPage />);
        };
        window.mount("north");
      `,
    },
    plugins: [{
      name: "fixture",
      setup(builder) {
        builder.onResolve({ filter: /^(@\/|next\/link$)/ }, args => ({ path: args.path, namespace: "fixture" }));
        builder.onLoad({ filter: /.*/, namespace: "fixture" }, () => ({ contents: `
          export default () => null;
          export const useFleetCopy = () => window.copy;
          export const useSession = () => window.session;
          export const FleetGuideButton = () => null;
          export const apiGet = path => new Promise((resolve, reject) => window.requests.push({ path, resolve, reject }));
        ` }));
      },
    }],
  });
  await page.setContent("<main></main>");
  await page.addStyleTag({ content: styles.css });
  await page.addScriptTag({ content: bundle.outputFiles[0].text });
}

const row = {
  id: "1", at: "2026-12-30T00:00:00Z", source: "Mobile", role: "org_driver", username: "driver",
  itemId: "wo-1", itemType: "Work order", itemLabel: "WO-41", action: "Updated", summary: "Status changed",
  vehicle: { name: "Van 07", licensePlate: "7A-1234" },
};
const feed = { items: [row], earliestAt: row.at, nextCursor: null };

test("audit controls and permissions in a real browser with delayed and failed API responses", async t => {
  const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH, headless: true });
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
  page.setDefaultTimeout(4000);
  const errors = [];
  page.on("pageerror", e => errors.push(e.message));
  await render(page);
  async function answer(index, result) {
    await page.waitForFunction(i => window.requests.length > i, index);
    return page.evaluate(([i, result]) => {
      const request = window.requests[i];
      if (typeof result === "number") request.reject(Object.assign(new Error(), { status: result }));
      else request.resolve(result);
      return request.path;
    }, [index, result]);
  }
  const button = name => page.getByRole("button", { name, exact: true });
  const first = page.locator("tbody tr button:visible").first();
  assert.equal(await answer(0, feed), "/organizations/north/audit-events");
  await first.waitFor();
  const lastLoad = await page.getByRole("status").innerText();
  await button("Refresh").click();
  await answer(1, 503);
  await page.getByRole("alert").waitFor();
  assert.equal(await page.getByRole("status").innerText(), lastLoad);
  assert.ok(await first.isVisible());
  await button("Retry").click();
  await answer(2, feed);
  await page.getByRole("alert").waitFor({ state: "hidden" });
  await page.locator('[aria-busy="false"]').waitFor();

  await first.press("Enter");
  const sheet = page.getByRole("dialog");
  await sheet.waitFor();
  await page.keyboard.press("Escape");
  await sheet.waitFor({ state: "hidden" });
  assert.ok(await first.evaluate(el => el === document.activeElement));
  await first.click();
  await answer(4, 404);
  await sheet.getByText(/no longer available/).waitFor();
  await button("Close").click();
  await first.waitFor();

  await page.setViewportSize({ width: 360, height: 740 });
  await page.getByRole("searchbox").fill("7A-1234");
  await button("Apply").click();
  assert.equal(await answer(5, feed), "/organizations/north/audit-events?search=7A-1234");
  await page.locator('[aria-busy="false"]').waitFor();
  await page.getByRole("button", { name: /Van 07/ }).click();
  const related = { ...row, id: "2", itemLabel: "WO-42" };
  await answer(6, { ...row, changes: [], related: [related] });
  await sheet.getByRole("button", { name: /WO-42/ }).click();
  assert.equal(await answer(7, { ...related, changes: [], related: [] }), "/organizations/north/audit-events/2");
  await sheet.getByRole("heading", { name: "WO-42" }).waitFor();
  await answer(3, { ...row, itemLabel: "Stale", related: [], changes: [] });
  assert.ok(await sheet.getByRole("heading", { name: "WO-42" }).isVisible());
  assert.ok(await sheet.evaluate(el => el.scrollWidth <= el.clientWidth));
  await button("Close").click();
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));

  await button("Refresh").click();
  await page.waitForFunction(() => window.requests.length === 9);
  await page.evaluate(() => window.mount("south"));
  const other = { ...feed, items: [{ ...row, itemLabel: "South only" }] };
  assert.equal(await answer(9, other), "/organizations/south/audit-events");
  await page.getByRole("button", { name: /South only/ }).waitFor();
  await answer(8, feed);
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
  assert.doesNotMatch(await page.locator("main").innerText(), /WO-41/);
  await button("Refresh").click();
  await answer(10, 403);
  await page.getByRole("alert").waitFor();
  assert.doesNotMatch(await page.locator("main").innerText(), /South only/);
  await page.evaluate(() => window.mount("third", "org_admin", "my"));
  await answer(11, feed);
  const copy = await page.evaluate(() => window.copy);
  await button(copy.filters).click();
  await page.getByLabel(copy.action, { exact: true }).fill(copy.reopened);
  await button(copy.apply).click();
  assert.equal(await answer(12, feed), "/organizations/third/audit-events?action=Reopened");
  await page.locator('[aria-busy="false"]').waitFor();
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
  for (const role of ["org_manager", "org_mechanic", "org_driver"]) {
    await page.evaluate(role => window.mount(role, role), role);
    await page.getByRole("alert").waitFor();
    await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
    assert.equal(await page.evaluate(() => window.requests.length), 13);
  }
  assert.deepEqual(errors, []);
});
