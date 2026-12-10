# AGENTS.md — Go Correctness-First Project

## Non-Negotiable Engineering Rules

1. **Handle every error explicitly**: Never ignore returned errors; wrap errors with `%w` for context.
2. **Race-free concurrency**: Every goroutine must have a clear cancellation/shutdown path (`context.Context`); always run tests with `-race`.
3. **Close all resources**: Always close HTTP response bodies, files, and DB rows (`bodyclose` is enforced).
4. **Honest completion**: Never claim work is done until `just gate` passes cleanly.

## Standard Commands

- Format: `just fmt`
- Static checks (`gofmt` + `go vet` + `golangci-lint`): `just check`
- Race-checked tests: `just test`
- Reachable vulnerability check: `just vuln`
- Full pre-completion gate: `just gate`
