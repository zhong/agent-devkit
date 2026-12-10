# AGENTS.md — Bash Correctness-First Scripts

## Non-Negotiable Engineering Rules

1. **Strict mode mandatory**: Place shell scripts under `scripts/` (or add extra paths to `justfile`); every script must start with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. **Quote all expansions**: Always quote `"${var}"` and `"$@"` to prevent word splitting and globbing bugs.
3. **macOS compatibility**: Remember macOS ships BSD `sed`/`grep`/`find`; avoid GNU-only flags unless documented.
4. **Honest completion**: Never claim work is done until `just gate` (`shfmt` + `shellcheck`) passes with zero warnings.

## Standard Commands

- Format (`shfmt`): `just fmt`
- Static checks (`shfmt -d` + `shellcheck`): `just check`
- Full pre-completion gate: `just gate`
