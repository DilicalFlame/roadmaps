//! The hunter library: code you wrote twice moves here, with a doc comment and a test.
//! A benchmark harness, a RESP codec, varints and a test cluster launcher are typical residents.

/// Returns the value at quantile `q` (0.0 to 1.0) of an already sorted slice of samples,
/// using the nearest rank method, or `None` for an empty slice.
pub fn quantile(sorted: &[u64], q: f64) -> Option<u64> {
    if sorted.is_empty() {
        return None;
    }
    let rank = (q.clamp(0.0, 1.0) * sorted.len() as f64).ceil() as usize;
    Some(sorted[rank.saturating_sub(1).min(sorted.len() - 1)])
}

#[cfg(test)]
mod tests {
    use super::quantile;

    #[test]
    fn nearest_rank() {
        let s: Vec<u64> = (1..=100).collect();
        assert_eq!(quantile(&s, 0.5), Some(50));
        assert_eq!(quantile(&s, 0.99), Some(99));
        assert_eq!(quantile(&s, 1.0), Some(100));
        assert_eq!(quantile(&s, 0.0), Some(1));
        assert_eq!(quantile(&[], 0.5), None);
    }
}
