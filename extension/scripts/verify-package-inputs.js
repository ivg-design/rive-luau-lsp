const fs = require("fs");
const path = require("path");

const extensionRoot = path.resolve(__dirname, "..");
const binaryName = process.platform === "win32" ? "luau-lsp.exe" : "luau-lsp";
const iconPath = path.join(extensionRoot, require("../package.json").icon);
const maxIconBytes = 1024 * 1024;
const requiredFiles = [
  path.join(extensionRoot, "bin", binaryName),
  path.join(extensionRoot, "definitions", "rive-globals.d.luau"),
  path.join(extensionRoot, "definitions", "luau-api-docs.json"),
  iconPath,
];

for (const file of requiredFiles) {
  let stat;
  try {
    stat = fs.statSync(file);
  } catch {
    throw new Error(`Required VSIX input is missing: ${file}`);
  }
  if (!stat.isFile() || stat.size === 0) {
    throw new Error(`Required VSIX input is not a non-empty file: ${file}`);
  }
  if (file === iconPath && stat.size > maxIconBytes) {
    throw new Error(
      `Marketplace icon exceeds 1024 KB (${stat.size} bytes): ${file}`
    );
  }
}

if (process.platform !== "win32") {
  fs.accessSync(requiredFiles[0], fs.constants.X_OK);
}

JSON.parse(fs.readFileSync(requiredFiles[2], "utf8"));
console.log(`VSIX inputs verified for ${binaryName}`);
