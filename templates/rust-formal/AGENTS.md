# AGENTS.md — Rust Verification-First Workspace

## Architecture Boundaries

- `crates/verified-core`: **Zero external runtime dependencies.** Put critical scalar invariants and any unavoidable `unsafe` primitives here so they remain verifiable by `google/anneal` (Lean 4) and `cargo +nightly miri`.
  - **Honest scope note**: In the starter template, `proofs/verified-core/request.json` verifies only `zero` (`selected_unit` starter). `checked_clamp` and `checked_div_exact` are covered by unit tests + Miri until explicitly added to `roots` (or `scope.kind = "crate"`) with Lean proofs.
- `crates/app`: **Safe Rust only (`#![forbid(unsafe_code)]`).** Business logic and CLI/service wiring live here.
- `proofs/verified-core`: Out-of-line Lean 4 specifications (`Spec.lean`), proofs (`Proof.lean`), and `request.json` verified by `google/anneal`.

## Non-Negotiable Engineering Rules

1. **No production panics**: Never use `.unwrap()`, `.expect()`, or `panic!()` outside `#[cfg(test)]`.
2. **Explicit suppressions & safety**: Prefer `#[expect(lint, reason = "...")]` over `#[allow(...)]` (enforced by `clippy::allow_attributes = "warn"` + `-D warnings`); every `unsafe` block requires a substantive `// SAFETY:` comment explaining caller preconditions.
3. **No bare boolean flags** in function signatures (`fn_params_excessive_bools = "deny"`): use enums or typed structs.
4. **No wrapper stacking**: Keep `RUSTC_WRAPPER` clean; run `just doctor` if build behavior looks off.
5. **Honest completion**: Never claim a task is done unless `just gate` passes with zero `fail` and zero `degraded` steps. Never claim a function is formally verified unless it is included in a passing, untainted Receipt v3.

## Standard Commands

- Pre-flight check: `just doctor`
- Fast static anti-cheat check (~10ms): `just audit-fast`
- Full local gate (audit + fmt + clippy + nextest + doctest + deny + machete + receipt): `just gate`
- Dynamic UB check on `verified-core`: `just miri`
- Formal Lean 4 verification (on native x86_64 Linux host / CI): `just verify-formal` / `just verify-formal-fast` (exits `3` on elaboration pass, never `0`) — or from macOS via SSH: `ANNEAL_SSH_HOST=user@x86-host just verify-formal-remote`
- Porting non-Rust code into Rust with behavioral parity: use `rust-anything` (`analyze` → `bridge` → `record --sandbox` → `diff` → `fuzz` → `gate`)

## Project-Local Skills

For formal verification work under `crates/verified-core` and `proofs/`, follow the bundled skills in `.agents/skills/`:
- `cargo-anneal` (CLI & Receipt v3)
- `spec-authoring` (body-last specs, anti-echo)
- `proof-scaling` (Lean proof scaling)
- `boundary-audit` (pre-ship TCB audit)
