const { readFileSync, writeFileSync } = process.getBuiltinModule("node:fs");
const path = require.resolve("next/dist/compiled/@next/font/dist/google/loader.js");
const contents = readFileSync(path, "utf8");
const original = String.raw`const ext = /\.(woff|woff2|eot|ttf|otf)$/.exec(googleFontFileUrl)[1];`;
const replacement = String.raw`const magics = { wOF2: "woff2", wOFF: "woff", OTTO: "otf" };
            const signature = fontFileBuffer.subarray(0, 4);
            const ext = /\.(woff|woff2|eot|ttf|otf)$/.exec(new URL(googleFontFileUrl).pathname)?.[1]
                ?? magics[signature.toString("ascii")]
                ?? (signature.readUInt32BE(0) === 0x00010000 ? "ttf" : null);
            if (!ext) throw new Error("Unexpected Google Fonts format.");`;
if (!contents.includes(original)) throw new Error("The installed Next.js font loader differs from the release workaround.");
writeFileSync(path, contents.replace(original, replacement));
