import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdtempSync, readFileSync, renameSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const site = fileURLToPath(new URL("../", import.meta.url));
const publicDir = join(site, "public");
const output = resolve(process.argv[3] ?? join(site, "../user-manual/exports"));
const locales = ["en", "my"];
const manualNames = {
  "fleet-portal": "fleet-portal-admin",
  "fleet-driver": "mobile-driver",
  "personal-mobile": "mobile-personal",
};
const mimeType = "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
const fileNames = Object.values(manualNames).flatMap(guide => locales.map(locale => `${guide}-${locale}.docx`));
const manifestName = "manifest.json";
const require = createRequire(import.meta.url);

function run(command, args, input) {
  const result = spawnSync(command, args, { input, stdio: [input === undefined ? "inherit" : "pipe", "inherit", "inherit"] });
  if (result.error) throw result.error;
  if (result.status !== 0) throw new Error(`${command} exited with status ${result.status}`);
}

function catalog(buildDir) {
  run(process.execPath, [
    require.resolve("typescript/bin/tsc"),
    "--project", join(site, "scripts/tsconfig.docs.json"),
    "--outDir", buildDir,
  ]);
  return {
    ...require(join(buildDir, "content/docs/catalog.js")),
    ...require(join(buildDir, "content/docs/labels.js")),
  };
}

function isDate(value) {
  const date = new Date(value);
  return /^\d{4}-\d{2}-\d{2}$/.test(value) &&
    !Number.isNaN(date.valueOf()) && date.toISOString().slice(0, 10) === value;
}

function validate({ guides, DOCS_IMPORTED_ON }) {
  if (!isDate(DOCS_IMPORTED_ON)) throw new Error("Invalid docs import date.");
  if (guides.length !== Object.keys(manualNames).length ||
    new Set(guides.map(guide => guide.slug)).size !== guides.length) {
    throw new Error("Check guide slugs and the manual filename list.");
  }

  for (const guide of guides) {
    if (!Object.hasOwn(manualNames, guide.slug)) throw new Error(`Missing manual filename for ${guide.slug}`);
    const en = guide.articles.en.map(article => article.slug);
    const my = guide.articles.my.map(article => article.slug);
    if (!en.length || new Set(en).size !== en.length || en.join("/") !== my.join("/")) {
      throw new Error(`Match English and Burmese article slugs and order in ${guide.slug}.`);
    }

    for (const locale of locales) {
      for (const article of guide.articles[locale]) {
        const label = `${guide.slug}/${article.slug} (${locale})`;
        if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(article.slug) || !article.title.trim() || !article.blocks.length) {
          throw new Error(`Incomplete article: ${label}`);
        }
        if (article.updatedOn !== undefined && !isDate(article.updatedOn)) throw new Error(`Invalid update date: ${label}`);
        for (const block of article.blocks) {
          if (block.kind === "screenshot" &&
            (!/^\/(?:docs|screenshots)\/[a-z0-9_-]+\.(?:webp|png|jpe?g)$/i.test(block.src) || !existsSync(join(publicDir, block.src)))) {
            throw new Error(`Missing public screenshot ${block.src}: ${label}`);
          }
          if (block.kind === "table" && (!block.headers.length || block.rows.some(row => row.length !== block.headers.length))) {
            throw new Error(`Invalid table row width: ${label}`);
          }
        }
      }
    }
  }
}

function digest(contents, algorithm) {
  return createHash(algorithm).update(contents).digest("hex");
}

function exportManuals({ guides, docsLabels, DOCS_IMPORTED_ON }) {
  const manuals = guides.flatMap(guide => locales.map(locale => ({
    filename: `${manualNames[guide.slug]}-${locale}.docx`,
    locale,
    ...guide.labels[locale],
    labels: docsLabels[locale],
    articles: guide.articles[locale].map(article => {
      const updatedOn = article.updatedOn ?? DOCS_IMPORTED_ON;
      const date = new Intl.DateTimeFormat(locale, { dateStyle: "long", timeZone: "UTC" }).format(new Date(updatedOn));
      return { ...article, date };
    }),
  })));
  run(process.env.DOCS_PYTHON ?? "python3",
    [join(site, "scripts/render-manuals.py"), publicDir, output],
    JSON.stringify(manuals));
  const files = Object.fromEntries(fileNames.map(filename => [
    filename, digest(readFileSync(join(output, filename)), "sha256"),
  ]));
  const tempManifest = join(output, `.${manifestName}.${process.pid}`);
  try {
    writeFileSync(tempManifest, JSON.stringify({ files }, null, 2) + "\n");
    renameSync(tempManifest, join(output, manifestName));
  } finally {
    rmSync(tempManifest, { force: true });
  }
  console.log(`Exported ${fileNames.length} Word manuals to ${output}`);
}

async function publishManuals() {
  const configPath = process.env.DOCS_DRIVE_MAP ?? join(site, "../user-manual/drive-map.local.json");
  const token = process.env.DOCS_DRIVE_ACCESS_TOKEN;
  if (!existsSync(configPath)) throw new Error("Create user-manual/drive-map.local.json or set DOCS_DRIVE_MAP before publishing.");
  if (!token) throw new Error("Set DOCS_DRIVE_ACCESS_TOKEN before publishing.");
  const files = JSON.parse(readFileSync(join(output, manifestName), "utf8")).files;
  const ids = JSON.parse(readFileSync(configPath, "utf8"));
  const uniqueIds = new Set(fileNames.map(filename => ids[filename]));
  if (uniqueIds.size !== fileNames.length || [...uniqueIds].some(id => typeof id !== "string" || !/^[\w-]+$/.test(id))) {
    throw new Error("Map all six filenames to distinct existing Drive file IDs.");
  }
  const manuals = fileNames.map(filename => {
    const contents = readFileSync(join(output, filename));
    if (files[filename] !== digest(contents, "sha256")) throw new Error(`Export again and review ${filename} before publishing.`);
    return { filename, contents, id: ids[filename], checksum: digest(contents, "md5") };
  });

  const headers = { Authorization: `Bearer ${token}` };
  const fields = "id,name,mimeType,md5Checksum,capabilities(canEdit)";
  async function drive(url, filename, options = {}) {
    const response = await fetch(url, { ...options, signal: AbortSignal.timeout(60_000) });
    if (!response.ok) throw new Error(`Drive returned HTTP ${response.status} for ${filename}.`);
    return response.json();
  }

  // Verify the whole destination set before replacing any file.
  for (const manual of manuals) {
    const metadata = await drive(
      `https://www.googleapis.com/drive/v3/files/${manual.id}?supportsAllDrives=true&fields=${fields}`,
      manual.filename, { headers },
    );
    if (metadata.name !== manual.filename || metadata.mimeType !== mimeType || !metadata.capabilities?.canEdit) {
      throw new Error(`Drive target must be an editable Word file named ${manual.filename}.`);
    }
    manual.changed = metadata.md5Checksum !== manual.checksum;
  }

  for (const manual of manuals) {
    if (!manual.changed) {
      console.log(`Already current: ${manual.filename}`);
      continue;
    }
    const updated = await drive(
      `https://www.googleapis.com/upload/drive/v3/files/${manual.id}?supportsAllDrives=true&uploadType=media&fields=id,md5Checksum`,
      manual.filename,
      { method: "PATCH", headers: { ...headers, "Content-Type": mimeType }, body: manual.contents },
    );
    if (updated.id !== manual.id || updated.md5Checksum !== manual.checksum) {
      throw new Error(`Could not verify the uploaded version of ${manual.filename}.`);
    }
    console.log(`Updated: ${manual.filename}`);
  }
}

try {
  const command = process.argv[2];
  if (command === "publish") {
    await publishManuals();
  } else if (command === "check" || command === "export") {
    const buildDir = mkdtempSync(join(tmpdir(), "autox-manuals-"));
    try {
      const source = catalog(buildDir);
      validate(source);
      if (command === "export") exportManuals(source);
    } finally {
      rmSync(buildDir, { force: true, recursive: true });
    }
  } else {
    throw new Error("Use check, export, or publish.");
  }
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
