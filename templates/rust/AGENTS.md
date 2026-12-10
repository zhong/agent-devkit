# AGENTS.md — Rust Correctness-First Project

## Non-Negotiable Engineering Rules

1. **No production panics**: Never use `.unwrap()`, `.expect()`, or `panic!()` outside `#[cfg(test)]`.
2. **Explicit suppressions & safety**: Prefer `#[expect(lint, reason = "...")]` over `#[allow(...)]` (enforced by `clippy::allow_attributes = "warn"` + `-D warnings`); every `unsafe` block requires a substantive `// SAFETY:` comment.
3. **No bare boolean flags**: Use enums or typed structs instead of raw `bool` parameters (`fn_params_excessive_bools = "deny"`).
4. **Honest completion**: Never claim work is done unless `just gate` passes with zero `fail` and zero `degraded` steps.

## Standard Commands

- Pre-flight check: `ohmyrust doctor --json`
- Fast static audit (~10ms): `ohmyrust audit --strict`
- Full pre-completion gate: `just gate` (or `ohmyrust gate --strict --receipt`)
- Clean `./target`: `ohmyrust clean --apply`
