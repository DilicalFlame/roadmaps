//! The hunter library: code you wrote twice moves here, with a doc comment and a test.
//! Varint codecs, page files, a test database helper and SQL loaders are typical residents.

/// Quotes an SQL identifier, doubling embedded double quotes, for the rare places
/// where a name cannot be a bound parameter.
pub fn quote_ident(name: &str) -> String {
    format!("\"{}\"", name.replace('"', "\"\""))
}

#[cfg(test)]
mod tests {
    use super::quote_ident;

    #[test]
    fn quotes_are_doubled() {
        assert_eq!(quote_ident("users"), "\"users\"");
        assert_eq!(quote_ident("a\"b"), "\"a\"\"b\"");
    }
}
