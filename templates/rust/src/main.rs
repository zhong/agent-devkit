#![forbid(unsafe_code)]

use std::process::ExitCode;

fn checked_div_exact(numerator: u64, denominator: u64) -> Option<u64> {
    if denominator == 0 || numerator % denominator != 0 {
        return None;
    }
    Some(numerator / denominator)
}

fn main() -> ExitCode {
    match checked_div_exact(24, 6) {
        Some(value) => {
            println!("{{PROJECT_NAME}} ok: {value}");
            ExitCode::SUCCESS
        }
        None => {
            eprintln!("error: exact division failed");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exact_division_handles_valid_and_invalid_inputs() {
        assert_eq!(checked_div_exact(24, 6), Some(4));
        assert_eq!(checked_div_exact(25, 6), None);
        assert_eq!(checked_div_exact(24, 0), None);
    }
}
