package hunter;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class HunterTest {
    @Test
    void parsesValidInts() {
        assertEquals(42, Hunter.parseIntOr(" 42 ", -1));
    }

    @Test
    void fallsBackOnBadInput() {
        assertEquals(-1, Hunter.parseIntOr("forty two", -1));
        assertEquals(-1, Hunter.parseIntOr(null, -1));
    }
}
