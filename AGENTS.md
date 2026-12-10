# AGENTS.md — Agent DevKit

## Repository Purpose

This repository is the single source of truth for Agent DevKit — a correctness-first,
multi-language AI Agent development kit across **Rust, Go, Python, TypeScript, and Bash**:

- `bin/dev-init`: Zero-dependency Python 3.9+ greenfield project scaffolder (`~/.local/bin/dev-init`).
- `bin/dev-doctor`: Zero-dependency Python 3.9+ host toolchain, LSP & skill health checker (`~/.local/bin/dev-doctor`).
- `bin/dev-upgrade`: Zero-dependency Python 3.9+ one-command upgrader for skills, symlinks & host components (`~/.local/bin/dev-upgrade`).
- `skills/dev-bootstrap/`: Single global bootstrap/retrofit Agent skill (`~/.agents/skills/dev-bootstrap`).
- `templates/`: Self-contained language templates (`rust`, `rust-formal`, `go`, `python`, `typescript`, `bash`).
- `docs/environment.md`: Reproducible setup guide for a fresh machine.

## Non-Negotiable Maintenance Rules

1. **Keep the global footprint minimal**: Do not add overlapping linters, unnecessary global MCP servers, or noisy language-specific global skills.
2. **Never break templates**: Any change to `bin/*` or `templates/*` must pass `just gate` (which verifies `dev-doctor`, `ruff` + strict `pyright` for Python 3.9, `shfmt`/`shellcheck`, and end-to-end `just gate` inside every generated template).
3. **Keep templates clean**: Never commit build artifacts (`target/`, `Cargo.lock`, `.venv/`, `node_modules/`, `receipt.json`) inside `templates/`.
4. **Honest completion**: Never claim a change is done unless `just gate` exits `0`.

## Standard Commands

- Check host toolchain & skills: `just doctor`
- Upgrade skills, symlinks & host components: `just upgrade` (supports `--skills-only`, `--tools-only`, `--dry-run`)
- Format & lint repo CLIs/scripts: `just fmt` / `just lint`
- Run full template regression suite: `just test-templates`
- Full pre-completion gate: `just gate`
