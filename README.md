<p align="center">
  <img src="assets/icon.svg" width="96" height="96" alt="Agent DevKit Logo">
</p>

<h1 align="center">Agent DevKit</h1>

<p align="center">
  <strong>A minimal, zero-overlap, correctness-first engineering kit for AI coding agents</strong><br>
  Claude Code · Antigravity CLI · Codex · pi — across <strong>Rust, Go, Python, TypeScript, and Bash</strong>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-10B981.svg" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux-1E293B.svg" alt="macOS and Linux">
  <img src="https://img.shields.io/badge/gate-just%20gate-22D3EE.svg" alt="Unified just gate">
</p>

## Design Philosophy

- **Hard deterministic gates over bloated prompts**: host CLI linters, typecheckers, and 4 official LSPs do the heavy lifting at zero token cost.
- **Minimal global footprint**: zero extra global MCP servers; only 3 sharp-boundary global skills (`ohmyrust`, `rust-anything`, `dev-bootstrap`).
- **One unified contract everywhere**: every generated or retrofitted repository exposes `just gate`.
- **Simple tools, smart agents**: `dev-init` handles deterministic greenfield scaffolding from 6 uniform self-contained templates; the `dev-bootstrap` skill guides AI agents to perform surgical brownfield retrofits directly against those templates.
- **Cross-platform**: `bin/dev-init`, `bin/dev-doctor`, and all 6 templates run natively on both **macOS** and **Linux** (verified in GitHub Actions on `ubuntu-24.04`).

## Repository Layout

```text
.
├── README.md                  # Overview, quick start & ready-to-paste agent prompts
├── LICENSE                    # MIT License
├── THIRD_PARTY_NOTICES.md     # Upstream copyright & license notices (google/anneal)
├── AGENTS.md                  # Rules for maintaining this kit
├── assets/
│   └── icon.svg               # Vector logo
├── justfile                   # Root gate: just doctor / upgrade / lint / test-templates / gate
├── bin/
│   ├── dev-init               # Zero-dep Python 3.9+ greenfield scaffolder (~/.local/bin/dev-init)
│   ├── dev-doctor             # Zero-dep Python 3.9+ host & skill health check (~/.local/bin/dev-doctor)
│   └── dev-upgrade            # Zero-dep Python 3.9+ one-command upgrader (~/.local/bin/dev-upgrade)
├── skills/
│   └── dev-bootstrap/         # Global bootstrap/retrofit skill source (~/.agents/skills/dev-bootstrap)
├── docs/
│   └── environment.md         # Reproducible setup guide (macOS & Linux)
└── templates/
    ├── rust/                  # Single-crate Rust CLI + ohmyrust strict gate + cargo audit
    ├── rust-formal/           # Rust Workspace (verified-core + app) + ohmyrust + Miri + google/anneal
    ├── go/                    # golangci-lint fmt/run v2 + go vet + go test -race + govulncheck
    ├── python/                # uv + ruff + pyright (strict, .venv bound) + pytest
    ├── typescript/            # biome (--error-on-warnings) + strict tsc --noEmit + native node tests
    └── bash/                  # shfmt + shellcheck (scripts/) + set -euo pipefail
```

## Quick Start

1. Install the host toolchains listed in [docs/environment.md](docs/environment.md) (macOS Homebrew or Linux package manager + `rustup`, `uv`, `go`, `pnpm`).
2. Link the CLIs and `dev-bootstrap` skill from this repository:

```bash
mkdir -p ~/.local/bin ~/.agents/skills
ln -sfn "$PWD/bin/dev-init" ~/.local/bin/dev-init
ln -sfn "$PWD/bin/dev-doctor" ~/.local/bin/dev-doctor
ln -sfn "$PWD/bin/dev-upgrade" ~/.local/bin/dev-upgrade
ln -sfn "$PWD/skills/dev-bootstrap" ~/.agents/skills/dev-bootstrap
dev-doctor
```

*(Link `~/.agents/skills/*` into whichever agent clients you use — `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills`; `pi` reads `~/.agents/skills/` natively. `dev-doctor` automatically skips uninstalled clients.)*

## Ready-to-Paste Prompts for AI Agents

### 1. Start a New Project (Greenfield)

**English:**
> "Use `dev-bootstrap` to initialize a new Go (or Python / TypeScript / Rust / `rust-formal`) project at `~/projects/my-app`, layer Bash script guardrails if needed, and verify `just gate` passes."

> "Use `dev-bootstrap` to initialize a monorepo at `~/projects/my-fullstack` with a Rust backend, TypeScript frontend, and Bash scripts, wired to a root `just gate`, and verify everything passes."

**中文：**
> “用我的最佳实践模板在 `~/projects/my-app` 初始化一个 Go（或 Python / TypeScript / Rust / rust-formal）项目，顺便叠加上 Bash 脚本规范，并跑通 `just gate`。”

> “按我的最佳实践在 `~/projects/my-fullstack` 初始化一个 Rust 后端 + TypeScript 前端 + Bash 脚本的多语言项目，根目录用 `just gate` 汇总校验并跑通。”

### 2. Retrofit an Existing Project (Brownfield, Non-Destructive)

**English:**
> "Use `dev-bootstrap` to non-destructively retrofit this repository: add missing linter/typecheck configs, `justfile`, and `AGENTS.md`, then run `just gate`. Fix small safe issues directly and ratchet any large legacy backlog without breaking business logic."

**中文：**
> “用我的最佳实践无损改造当前项目：补齐门禁配置、`justfile` 和 `AGENTS.md`，跑一遍 `just gate`；小问题直接修掉，历史遗留大债务按渐进收敛列出清单，不要破坏现有业务逻辑。”

## CLI Quick Reference

```bash
dev-doctor                                     # Verify host tools, LSPs & active agent skills
dev-upgrade                                    # Upgrade Agent DevKit, all skills, symlinks & toolchains
dev-upgrade --skills-only                      # Fast upgrade: git pull + skills + client symlinks only
dev-upgrade --dry-run                          # Preview all upgrade actions without making changes
dev-init list                                  # List available templates
dev-init templates-path                        # Print canonical templates directory path
dev-init rust ~/projects/my-cli                # Standard Rust CLI with ohmyrust + cargo audit
dev-init rust-formal ~/projects/my-kernel      # Rust Workspace + Miri + google/anneal (Lean 4)
dev-init go ~/projects/my-service              # Go service with golangci-lint v2 & -race
dev-init python ~/projects/my-tool             # Python project with uv + ruff + strict pyright
dev-init ts ~/projects/my-web                  # TypeScript project with biome + strict tsc
dev-init bash ~/projects/my-scripts            # Bash scripts project with shfmt + shellcheck
```

## Formal Verification (`google/anneal`)

Projects created from `templates/rust-formal/` separate a zero-dependency `crates/verified-core`
kernel from the safe application layer `crates/app`. Run `just gate` + `just miri` locally on
macOS or Linux, and run Lean 4 verification on a native `x86_64` Linux host or CI:

```bash
just verify-formal                                     # Full verification (emits Receipt v3) on x86_64 Linux / CI
just verify-formal-fast                                # Fast check (exits 3 on elaboration pass; never 0) on x86_64 Linux
ANNEAL_SSH_HOST=user@x86-host just verify-formal-remote  # Sync over SSH to x86_64 Linux & fetch Receipt v3
```

## Ecosystem & Credits

- [`agnogad/ohmyrust`](https://github.com/agnogad/ohmyrust) — Rust strict verification gate, anti-cheat static audit, and BeautifulRust-inspired Clippy policy.
- [`erkamyaman/rust-anything`](https://github.com/erkamyaman/rust-anything) — Parity-verified incremental migration from non-Rust codebases to Rust.
- [`google/anneal`](https://github.com/google/anneal) — Out-of-line Lean 4 formal verification for Rust crates.

## License

Licensed under the [MIT License](LICENSE). See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for bundled upstream notices.
