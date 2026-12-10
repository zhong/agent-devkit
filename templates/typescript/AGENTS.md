# AGENTS.md — TypeScript Correctness-First Project

## Non-Negotiable Engineering Rules

1. **Strict types only**: Keep `strict`, `noUncheckedIndexedAccess`, and `exactOptionalPropertyTypes` enabled; never introduce `any` or unsafe `as` casts without justification.
2. **Explicit async handling**: Never leave floating Promises unhandled.
3. **Biome for lint & format**: Keep code passing `biome check .` with zero warnings.
4. **Honest completion**: Never claim work is done until `just gate` passes cleanly.

## Standard Commands

- Format: `just fmt`
- Static & type checks (`biome` + `tsc --noEmit`): `just check`
- Tests: `just test`
- Full pre-completion gate: `just gate`
