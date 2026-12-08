package budget;

import java.util.Locale;

/** Helpers for reading and displaying dollar amounts. */
public final class Money {
    private Money() { }

    /**
     * Parses text such as "25", "25.5", "$1,250.00" or ".75".
     * At most two decimal places are allowed. Throws IllegalArgumentException if invalid.
     */
    public static double parse(String text) {
        if (text == null || text.trim().isEmpty()) {
            throw new IllegalArgumentException("Please enter an amount.");
        }
        String cleaned = text.trim().replace("$", "").replace(",", "");
        if (!cleaned.matches("\\d+(\\.\\d{0,2})?|\\.\\d{1,2}")) {
            throw new IllegalArgumentException("Enter an amount like 25 or 25.50.");
        }
        return Double.parseDouble(cleaned);
    }

    /** Formats a number as dollars, e.g. 1234.5 becomes "$1,234.50". */
    public static String format(double amount) {
        if (amount < 0) {
            return "-" + format(-amount);
        }
        return String.format(Locale.US, "$%,.2f", amount);
    }
}
