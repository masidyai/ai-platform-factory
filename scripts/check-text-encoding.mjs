import { readdir, readFile } from "node:fs/promises";
import path from "node:path";

const root = process.cwd();
const extensions = new Set([".json", ".jsonc", ".toml", ".yaml", ".yml"]);
const skipped = new Set(["node_modules", ".git", "dist", ".wrangler"]);

async function walk(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];

  for (const entry of entries) {
    if (entry.isDirectory()) {
      if (!skipped.has(entry.name)) files.push(...await walk(path.join(directory, entry.name)));
    } else if (extensions.has(path.extname(entry.name))) {
      files.push(path.join(directory, entry.name));
    }
  }

  return files;
}

const files = await walk(root);
const bomFiles = [];

for (const file of files) {
  const bytes = await readFile(file);
  if (bytes.length >= 3 && bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf) {
    bomFiles.push(path.relative(root, file));
  }
}

if (bomFiles.length) {
  console.error(`UTF-8 BOM detected in JSON/config files:\n${bomFiles.map((file) => ` - ${file}`).join("\n")}`);
  process.exit(1);
}

console.log("Text encoding check passed.");
