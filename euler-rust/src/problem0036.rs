/// Problem 36: [Double-base Palindromes](https://projecteuler.net/problem=36)

use crate::palindrome::Palindrome;

pub struct Problem0036 { }

impl Problem0036 {
    /// Find the sum of all numbers, less than one million, which are
    /// palindromic in base 2 and base 10.
    #[must_use]
    pub fn solve(below: u32) -> u32 {
        (1..below)
            .filter(|n| Self::double_palindrome(*n))
            .sum()
    }

    pub fn double_palindrome(n: u32) -> bool {
        Palindrome::is_palindrome(n) && Palindrome::is_palindrome_base2(n)
    }

    #[must_use]
    pub fn output() -> String {
        format!("Problem 36 answer is {}", Problem0036::solve(1_000_000))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_solve_example() {
        assert_eq!(true, Problem0036::double_palindrome(585));
    }

    #[test]
    #[ignore]
    fn test_solve_problem() {
        let answer = Problem0036::solve(1_000_000);
        assert_eq!(872187, answer);
    }
}
