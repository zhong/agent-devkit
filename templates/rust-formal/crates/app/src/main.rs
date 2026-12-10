#![forbid(unsafe_code)]

use std::fmt;
use std::process::ExitCode;

#[derive(Debug, PartialEq, Eq)]
enum AppError {
    InvalidBounds { min: u64, max: u64 },
    InvalidExactDivision { numerator: u64, denominator: u64 },
}

impl fmt::Display for AppError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidBounds { min, max } => {
                write!(f, "invalid clamp bounds: min ({min}) > max ({max})")
            }
            Self::InvalidExactDivision {
                numerator,
                denominator,
            } => write!(
                f,
                "exact division failed for numerator={numerator}, denominator={denominator}"
            ),
        }
    }
}

fn run_demo() -> Result<u64, AppError> {
    let base = verified_core::zero();
    let clamped = verified_core::checked_clamp(base.saturating_add(24), 0, 100)
        .ok_or(AppError::InvalidBounds { min: 0, max: 100 })?;
    verified_core::checked_div_exact(clamped, 6).ok_or(AppError::InvalidExactDivision {
        numerator: clamped,
        denominator: 6,
    })
}

fn main() -> ExitCode {
    match run_demo() {
        Ok(result) => {
            println!("verified-core demo ok: {result}");
            ExitCode::SUCCESS
        }
        Err(err) => {
            eprintln!("error: {err}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn demo_pipeline_returns_expected_quotient() {
        assert_eq!(run_demo(), Ok(4));
    }
}
