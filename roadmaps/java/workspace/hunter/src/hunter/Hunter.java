package hunter;

/**
 * Your own library. The second time you write the same helper in a quest,
 * move it into this package (or a subpackage) with a doc comment and a test.
 */
public final class Hunter {
    private Hunter() {}

    /**
     * Parses an int, returning a fallback instead of throwing on bad input.
     *
     * @param text the text to parse, may be null
     * @param fallback the value returned when text is not a valid int
     * @return the parsed value or the fallback
     */
    public static int parseIntOr(String text, int fallback) {
        if (text == null) return fallback;
        try {
            return Integer.parseInt(text.strip());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }
}
