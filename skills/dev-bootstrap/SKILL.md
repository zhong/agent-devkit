---
name: dev-bootstrap
description: >-
  Bootstrap a new correctness-first project OR non-destructively retrofit an
  existing repository (Rust, Go, Python, TypeScript, Bash, or mixed monorepo)
  using Agent DevKit's pre-verified templates and `dev-init` CLI. Use ONLY when the
  user asks to initialize a new project, adopt best-practice guardrails
  (`AGENTS.md`, `justfile`, linters, typecheckers, `ohmyrust`), or retrofit an
  existing codebase. Takes precedence over bare `ohmyrust new` or `rust-anything new`
  when starting a new Rust project. Do not use during ordinary feature work in an
  already-configured repository.
---

# dev-bootstrap

Two modes backed by `dev-init` (resolved from `PATH`; run `dev-init list` or `dev-init templates-path`):
1. **New project (Greenfield)** — stamp a self-contained template and pass `just gate`.
2. **Existing project (Brownfield Retrofit)** — inspect the repo, merge missing guardrails from the reference templates without breaking business code, and ratchet legacy debt honestly.

## Mode 1: New Project (Greenfield)

| Template | Stack & Gate (`just gate`) |
| :--- | :--- |
| `rust` | Single-crate Rust CLI + `ohmyrust` strict lints + `clippy` + `nextest` + `deny` + `machete` + receipt |
| `rust-formal` | Rust Workspace (`verified-core` + `app`) + `ohmyrust` + `miri` + `google/anneal` (Lean 4 on native x86_64 Linux / SSH) |
| `go` | `golangci-lint fmt` + `go vet` + `golangci-lint` v2 + `go test -race` + `govulncheck` |
| `python` | `uv` + `ruff` (format + lint) + `pyright` (strict, bound to `.venv`) + `pytest` |
| `ts` | `biome` (`--error-on-warnings`, `noExplicitAny`, `noFloatingPromises`) + strict `tsc --noEmit` + `node --test` |
| `bash` | `shfmt` + `shellcheck` (`scripts/`) + `set -euo pipefail` |

Workflow:
1. **Single language**: run `dev-init <template> <target-dir> [--name <name>]` (supports `.` for an empty directory).
2. **Multi-language or +Bash scripts**: scaffold each subproject with `dev-init`. If shell scripts live alongside another stack, read `$(dev-init templates-path)/bash/{.shellcheckrc,justfile}`, add `.shellcheckrc`, and wire a `check-sh` recipe into `justfile`'s `gate`. For monorepos, create a thin root `justfile` + `AGENTS.md` delegating `just gate` to every subproject.
3. **Framework customization**:
   - Layer requested frameworks (Next.js / React / Vite / FastAPI / Axum / etc.) without weakening core lint/typecheck gates.
   - For bundled frontend TypeScript apps (Next.js / Vite), switch `tsconfig.json` `moduleResolution` to `"bundler"` (and relax `exactOptionalPropertyTypes` only if third-party JSX types require it), while keeping `strict`, `noUncheckedIndexedAccess`, `noExplicitAny`, and `noFloatingPromises` enforced.
4. **Verify**: run `just gate` (Python & TS templates auto-sync `.venv` / `node_modules` if missing) and confirm exit `0` before handing back.

## Mode 2: Existing Project Retrofit (Brownfield)

**Hard rule: NEVER destructively overwrite existing source code, manifests, `justfile`, `AGENTS.md`, or working linter setups.**

Follow this 4-step protocol:

### Step 1 — Inspect Repo & Reference Templates (Read-Only)
1. Locate the canonical templates via `dev-init templates-path` and inspect the target repository's layout (`Cargo.toml`, `go.mod`, `pyproject.toml`, `package.json`, `tsconfig.json`, `scripts/`, nested subprojects).
2. For Rust repos, also run `ohmyrust doctor --json --cwd <repo>` and `ohmyrust audit --cwd <repo> --json`.
3. Respect existing conventions:
   - If a TS/JS repo already has ESLint + Prettier configured, wire them into `just check` instead of ripping them out for Biome unless the user asks to migrate.
   - If a Python repo already uses Poetry/Hatch/PDM instead of `uv`, preserve its runner in `justfile` unless the user asks to migrate.
   - If `AGENTS.md` or `justfile` already exists, **merge/append** cleanly instead of replacing domain notes or existing recipes.

### Step 2 — Non-Destructive Guardrail Merge
Read the matching files from `$(dev-init templates-path)/<lang>/` and copy or surgically merge only what is missing:
- **Rust**: copy missing `clippy.toml`, `deny.toml`, `rust-toolchain.toml`, `.ohmyrust/project.json`; merge `[lints]` / `[workspace.lints]` into `Cargo.toml`; ensure `/.ohmyrust/receipt.json` is in `.gitignore`, `justfile` exposes `gate: ohmyrust gate --strict --receipt`, and `AGENTS.md` states zero-prod-panic / `// SAFETY:` / `#[expect(lint, reason = "...")]`.
- **Go**: copy missing `.golangci.yml`; wire `justfile` with `golangci-lint fmt -d`, `go vet`, `golangci-lint run`, `go test -race`, `govulncheck`.
- **Python**: merge `[tool.ruff]` and `[tool.pyright]` (`venvPath = "."`, `venv = ".venv"`) into `pyproject.toml`; wire `just gate`.
- **TypeScript**: copy missing `biome.json` (if no ESLint/Prettier); tighten `tsconfig.json` (`strict`, `noUncheckedIndexedAccess`) where safe; wire `just gate`.
- **Bash**: copy missing `.shellcheckrc`; add fail-closed `shfmt -d` + `shellcheck -x` into `justfile` (`check-sh` wired into `gate`).
- **Mixed monorepo**: retrofit each subproject and wire a thin root `justfile` calling every subproject's `just gate`.

### Step 3 — Baseline & Ratchet Legacy Findings (Anti-Cheat Rule)
Run `just gate` once to see real findings:
- **Never cheat**: never hide real bugs with bare `#[allow(...)]`, `# type: ignore`, `//nolint`, or `as any`.
- **Small backlog (≤ ~20 mechanical/safe issues)**: fix them cleanly right away so `just gate` passes green.
- **Large legacy backlog (> ~20 issues or risky behavioral changes)**: **ratchet** rather than rewriting unrelated business logic:
  - **Rust**: keep strict lints active; use `ohmyrust waive <RULE> --file <path> --reason "legacy debt: ..."` only for explicit scoped debt, or fix file-by-file.
  - **Go**: enable `golangci-lint run --new-from-rev=<base-commit>` in `just check` so all new/touched code stays clean while listing existing debt.
  - **Python**: start `pyright` at `typeCheckingMode = "standard"` (or scope strictness to new modules) if `strict` floods legacy code; list top debt files.
  - **TypeScript**: keep `tsc --noEmit` green; if `noUncheckedIndexedAccess` causes massive churn, stage it and report exact error count for the user to decide.
  - **Bash**: fix clear quoting/`set -euo pipefail` bugs when safe; flag risky scripts before changing behavior.

### Step 4 — Honest Verification & Report
Re-run `just gate`, then report concisely:
1. Guardrails added or merged (clickable file links).
2. Issues fixed cleanly vs scoped legacy debt/ratchets left for follow-up.
3. Exact `just gate` exit status (never claim green if any check failed or degraded).
