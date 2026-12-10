//! Zero-dependency core kernel.
//!
//! Keep this crate free of external runtime dependencies so critical invariants
//! and any future `unsafe` primitives can be formally verified with `google/anneal`.
//!
//! Note: Only `zero` is wired into `proofs/verified-core/request.json` (`selected_unit`
//! starter). `checked_clamp` and `checked_div_exact` are verified by unit tests + Miri
//! until added to `roots` (or whole-crate scope) with corresponding Lean 4 proofs.

/// Canonical scalar baseline verified by `proofs/verified-core/Proof.lean`.
#[must_use]
pub fn zero() -> u64 {
    0
}

/// Clamps `value` into `[min_bound, max_bound]`, returning `None` if bounds are inverted.
///
/// # Examples
///
/// ```
/// use verified_core::checked_clamp;
///
/// assert_eq!(checked_clamp(15, 0, 10), Some(10));
/// assert_eq!(checked_clamp(5, 10, 0), None);
/// ```
#[must_use]
pub const fn checked_clamp(value: u64, min_bound: u64, max_bound: u64) -> Option<u64> {
    if min_bound > max_bound {
        return None;
    }
    if value < min_bound {
        Some(min_bound)
    } else if value > max_bound {
        Some(max_bound)
    } else {
        Some(value)
    }
}

/// Computes `numerator / denominator` only when `denominator != 0` and exact division holds.
#[must_use]
pub const fn checked_div_exact(numerator: u64, denominator: u64) -> Option<u64> {
    if denominator == 0 || numerator % denominator != 0 {
        return None;
    }
    Some(numerator / denominator)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn zero_returns_zero() {
        assert_eq!(zero(), 0);
    }

    #[test]
    fn checked_clamp_handles_valid_and_inverted_bounds() {
        assert_eq!(checked_clamp(5, 0, 10), Some(5));
        assert_eq!(checked_clamp(0, 3, 10), Some(3));
        assert_eq!(checked_clamp(42, 3, 10), Some(10));
        assert_eq!(checked_clamp(5, 10, 3), None);
    }

    #[test]
    fn checked_div_exact_rejects_zero_and_remainder() {
        assert_eq!(checked_div_exact(12, 3), Some(4));
        assert_eq!(checked_div_exact(12, 5), None);
        assert_eq!(checked_div_exact(12, 0), None);
    }
}
