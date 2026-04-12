/// Problem 37: [Truncatable Primes](https://projecteuler.net/problem=37)

use crate::primes::Primes;

pub struct Problem0037 { }

impl Problem0037 {
    /// Find the sum of the only eleven primes that are both truncatable from
    /// left to right and right to left.
    #[must_use]
    pub fn solve() -> u32 {
        let primes = Primes::new(1_000_000).unwrap();
        let mut count = 0;
        let mut total: u32 = 0;
        for n in 10..=std::u32::MAX {
            if !primes.test(n).unwrap() {
                continue;
            } else if Self::is_truncatable_prime(n, &primes) {
                total = total + n;
                count = count + 1;
                if count >= 11 {
                    break;
                }
            }
        }
        total
    }

    /// [Explanation of "truncatable" primes:] The number 3797 has an interesting
    /// property. Being prime itself, it is possible to continuously remove digits
    /// from left to right, and remain prime at each stage: 3797, 797, 97, and 7.
    /// Similarly we can work from right to left: 3797, 379, 37, and 3.
    pub fn is_truncatable_prime(n: u32, primes: &Primes) -> bool {
        // NB 1 is neither prime nor composite
        let mut s: String = n.to_string();
        while !s.is_empty() {
            let n: u32 = s.parse().unwrap();
            if (n == 1) || !primes.test(n).unwrap() {
                return false;
            } else {
                s.remove(0);
            }
        }
        let mut t: String = n.to_string();
        while !t.is_empty() {
            let n: u32 = t.parse().unwrap();
            if (n == 1) || !primes.test(n).unwrap() {
                return false;
            } else {
                t.pop();
            }
        }
        true
    }

    #[must_use]
    pub fn output() -> String {
        format!("Problem 37 answer is {}", Self::solve())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_solve_example() {
        let primes = Primes::new(1_000_000).unwrap();
        assert_eq!(true, Problem0037::is_truncatable_prime(3797, &primes));
    }

    #[test]
    #[ignore]
    fn test_solve_problem() {
        let answer = Problem0037::solve();
        assert_eq!(748317, answer);
    }
}
