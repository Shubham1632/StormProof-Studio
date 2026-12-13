# StormProof

Local template for the StormProof thesis. The playground sends a topology to the API. The compiler canonicalizes it, emits a Lean data term, and the API checks that file in Docker. The generated file is written to a temporary directory and deleted after the check.

## Layout

- `apps/web` — TypeScript Vite app, managed with pnpm
- `apps/api` — Python FastAPI app (`routes`, `schemas`, `compiler`, `lean_runner`)
- `lean/StormProof` — Storm library source. The Docker image builds it. Generated files are never written here.

The web app uses TypeScript 5.9 because `openapi-typescript` peers on TypeScript 5. `pnpm gen:api` reads the FastAPI OpenAPI schema and writes `apps/web/src/api/schema.ts`. That file is the frontend contract. Do not edit it by hand.

## Prerequisites

- Node.js and pnpm 11
- Python 3.11+
- Docker Desktop, running

## API

```bash
cd apps/api
python -m venv .venv
.venv/Scripts/python -m pip install -e .
.venv/Scripts/python -m unittest tests.test_compiler
.venv/Scripts/uvicorn stormproof.main:app --reload --port 8000
```

On macOS or Linux, the venv interpreter is `.venv/bin/python`.

## Lean image

From the repository root, with Docker Desktop running:

```bash
docker compose build
```

The first build downloads the pinned Lean toolchain (`leanprover/lean4:v4.36.0`) and builds the library into the image. A check mounts its temporary directory at `/opt/stormproof/checkrun` inside the container, because this Lean release only checks files inside the package root. `docker compose run --rm` deletes that container, and the API deletes the temporary directory. The library source in git is not modified.

## Lean code generation

After validating a topology, click **Generate code** to ask Hugging Face Inference Providers for a proof of `StormProof.topologySafetyGoal`. The API supplies the canonical topology and relevant StormProof Lean modules, assembles the final Lean file, and checks it in Docker. Generated output is marked certified only when Lean accepts it and its axiom audit contains no `sorryAx` or unexpected axioms.

Set `HF_TOKEN` and `HF_MODEL` in the API server environment. For local API development, copy `apps/api/.env.example` to `apps/api/.env`, fill in your token and chosen Hugging Face model ID, then start the API from `apps/api` with:

```bash
.venv/Scripts/uvicorn stormproof.main:app --reload --port 8000 --env-file .env
```

The token stays on the API server and is never sent to the web app. The first generation request also requires Docker Desktop and the built Lean image.

## Web

```bash
cd apps/web
pnpm install
pnpm gen:api
pnpm dev
```

Open http://localhost:5173 and validate a topology, then click **Generate code**. The API base URL defaults to `http://localhost:8000`. Override it with `VITE_API_URL`.

## Notes

The Lean image must be rebuilt after changing source files under `lean/StormProof`.
