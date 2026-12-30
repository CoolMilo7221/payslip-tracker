// Run after editing index.html:  node tools/finalize.mjs [file]
// The page's Content-Security-Policy only lets scripts run whose exact SHA-256 hash it lists,
// and only lets the page talk to the servers it names. This updates both:
//  - script-src hash  -> matches the current inline <script>
//  - connect-src      -> Gemini + the Supabase project set in CLOUD_URL
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";

const file = process.argv[2] || fileURLToPath(new URL("../index.html", import.meta.url));
let html = readFileSync(file, "utf8");

const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)];
if (scripts.length !== 1) throw new Error(`Expected exactly one inline <script>, found ${scripts.length}`);
const hash = createHash("sha256").update(scripts[0][1], "utf8").digest("base64");

const urlMatch = scripts[0][1].match(/var CLOUD_URL\s*=\s*'([^']*)'/);
const cloudUrl = urlMatch ? urlMatch[1].trim() : "";
const connect = ["https://generativelanguage.googleapis.com"];
if (cloudUrl) connect.push(new URL(cloudUrl).origin);

html = html.replace(/script-src 'sha256-[^']+'/, `script-src 'sha256-${hash}'`);
html = html.replace(/connect-src [^;]+;/, `connect-src ${connect.join(" ")};`);
writeFileSync(file, html);
console.log(`CSP updated in ${file}\n  script hash: ${hash}\n  connect-src: ${connect.join(" ")}`);
