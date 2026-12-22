package pk.edu.comsats.csc418;

/**
 * Personal formula for FA23-BSE-022, so N = 22:
 * K = (22 mod 9) + 2 = 6 and C = 22 mod 13 = 9.
 */
public class ScoreCalculator {

    static final int K = 6;
    static final int C = 9;

    /** score(x) = x * K + C */
    public int score(int x) {
        return x * K + C;
    }
}
