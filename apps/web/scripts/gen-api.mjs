import { spawnSync } from "node:child_process"
import { fileURLToPath } from "node:url"
import path from "node:path"

const webRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const apiRoot = path.resolve(webRoot, "../api")
const python = path.join(apiRoot, ".venv", "Scripts", "python.exe")
const openapiPath = path.join(webRoot, "openapi.json")
const schemaPath = path.join(webRoot, "src", "api", "schema.ts")

const dump = spawnSync(
  python,
  [
    "-c",
    [
      "import json",
      "from pathlib import Path",
      "from stormproof.main import app",
      `Path(${JSON.stringify(openapiPath)}).write_text(json.dumps(app.openapi(), indent=2) + "\\n", encoding="utf-8")`,
    ].join("; "),
  ],
  { cwd: apiRoot, stdio: "inherit" },
)

if (dump.status !== 0) {
  process.exit(dump.status ?? 1)
}

const generator = path.join(webRoot, "node_modules", "openapi-typescript", "bin", "cli.js")
const generated = spawnSync(process.execPath, [generator, openapiPath, "-o", schemaPath], {
  cwd: webRoot,
  stdio: "inherit",
})

process.exit(generated.status ?? 1)
