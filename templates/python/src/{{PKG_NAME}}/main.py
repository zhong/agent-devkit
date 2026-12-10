"""Minimal typed entrypoint for {{PROJECT_NAME}}."""

from __future__ import annotations


def safe_div(numerator: int, denominator: int) -> int | None:
    """Return integer quotient or None when denominator is zero."""
    if denominator == 0:
        return None
    return numerator // denominator


def main() -> int:
    result = safe_div(42, 6)
    if result is None:
        return 1
    print(f"{{PROJECT_NAME}} ok: {result}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
