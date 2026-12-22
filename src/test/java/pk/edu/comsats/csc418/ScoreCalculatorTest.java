package pk.edu.comsats.csc418;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class ScoreCalculatorTest {

    private final ScoreCalculator calc = new ScoreCalculator();

    @Test
    void scoreOfZeroIsC() {
        assertEquals(9, calc.score(0));
    }

    @Test
    void scoreOfFive() {
        assertEquals(39, calc.score(5));
    }

    @Test
    void scoreOfTen() {
        assertEquals(69, calc.score(10));
    }

    @Test
    void scoreOfNegativeNumber() {
        assertEquals(-3, calc.score(-2));
    }
}
