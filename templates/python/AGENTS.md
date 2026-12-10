# AGENTS.md — Python Correctness-First Project

## Non-Negotiable Engineering Rules

1. **Always use `uv`**: Never invoke bare `pip` or system `python3`; manage dependencies via `uv add` / `uv run`.
2. **Strict static typing**: All functions must carry full type annotations and pass `pyright` in `strict` mode.
3. **No silent error swallowing**: Never write bare `except:` or `except Exception: pass`.
4. **Honest completion**: Never claim work is done until `just gate` passes cleanly.

## Standard Commands

- Sync environment: `just sync`
- Format: `just fmt`
- Static & type checks (`ruff` + `pyright`): `just check`
- Tests (`uv run pytest`): `just test`
- Full pre-completion gate: `just gate`
