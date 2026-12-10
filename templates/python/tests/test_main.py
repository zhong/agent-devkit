import pytest

from {{PKG_NAME}}.main import safe_div


@pytest.mark.parametrize(
    ("numerator", "denominator", "expected"),
    [
        (42, 6, 7),
        (1, 0, None),
    ],
)
def test_safe_div(numerator: int, denominator: int, expected: int | None) -> None:
    assert safe_div(numerator, denominator) == expected
