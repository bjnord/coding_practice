/// Problem 38: [Pandigital Multiples](https://projecteuler.net/problem=38)

use itertools::Itertools;

pub struct Problem0038 { }

impl Problem0038 {
    /// Find the largest 1 to 9 pandigital 9-digit number that can be formed as
    /// the concatenated product of an integer with (1, 2, …, n) where n > 1.
    #[must_use]
    pub fn solve() -> String {
        let numbers: Vec<String> = (1..=9_999)
            .map(|n| Self::pandigital(n))
            .collect();
        numbers.iter().max().unwrap().to_string()
    }

    pub fn pandigital(n: u32) -> String {
        let mut s: String = String::new();
        for i in 1..=std::u32::MAX {
            s = s + &(n * i).to_string();
            if s.len() >= 9 {
                break;
            }
        }
        if !Self::is_pandigital(&s) {
            return String::new();
        }
        s
    }

    fn is_pandigital(s: &String) -> bool {
        let sorted = s.chars().sorted().collect::<String>();
        sorted == "123456789"
    }

    #[must_use]
    pub fn output() -> String {
        format!("Problem 38 answer is {}", Self::solve())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_solve_examples() {
        assert_eq!("192384576", Problem0038::pandigital(192));
        assert_eq!("918273645", Problem0038::pandigital(9));
        assert_eq!("", Problem0038::pandigital(25));  // 9-digit non-pandigital
        assert_eq!("", Problem0038::pandigital(42));  // 7-digit -> 10-digit
    }

    #[test]
    #[ignore]
    fn test_solve_problem() {
        let answer = Problem0038::solve();
        assert_eq!("932718654", answer);
    }
}
