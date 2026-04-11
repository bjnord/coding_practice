/// Palindrome functions

pub struct Palindrome { }

impl Palindrome {
    /// Is `n` a palindrome in base 10?
    pub fn is_palindrome(n: u32) -> bool {
        let s: String = n.to_string();
        let t: String = s.chars().rev().collect();
        s == t
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_is_palindrome() {
        assert_eq!(true, Palindrome::is_palindrome(102201));
        assert_eq!(true, Palindrome::is_palindrome(2112));
        assert_eq!(true, Palindrome::is_palindrome(81518));
    }

    #[test]
    fn test_not_is_palindrome() {
        assert_eq!(false, Palindrome::is_palindrome(101201));
        assert_eq!(false, Palindrome::is_palindrome(2312));
        assert_eq!(false, Palindrome::is_palindrome(82518));
    }
}
