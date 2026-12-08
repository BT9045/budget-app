package budget;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

/** A person using the app: a username, their monthly income, and their expenses. */
public class User {
    private static final Pattern VALID_USERNAME = Pattern.compile("[a-z0-9_-]{3,20}");

    private final String username;
    private double income; // 0 means "not set yet"
    private final List<Expense> expenses = new ArrayList<>();

    public User(String username) {
        if (!isValidUsername(username)) {
            throw new IllegalArgumentException(
                    "Username must be 3-20 characters: letters, numbers, hyphen or underscore.");
        }
        this.username = normalizeUsername(username);
    }

    /** Usernames are not case-sensitive: "Alice" and "alice" are the same person. */
    public static String normalizeUsername(String raw) {
        return raw == null ? "" : raw.trim().toLowerCase(Locale.ROOT);
    }

    public static boolean isValidUsername(String raw) {
        return VALID_USERNAME.matcher(normalizeUsername(raw)).matches();
    }

    public String getUsername() { return username; }

    public double getIncome() { return income; }

    public void setIncome(double income) {
        if (Double.isNaN(income) || Double.isInfinite(income) || income <= 0 || income > Expense.MAX_AMOUNT) {
            throw new IllegalArgumentException("Income must be greater than zero.");
        }
        this.income = income;
    }

    public void addExpense(Expense expense) {
        if (expense == null) throw new IllegalArgumentException("Expense is required.");
        expenses.add(expense);
    }

    public void removeExpense(int index) {
        if (index < 0 || index >= expenses.size()) {
            throw new IllegalArgumentException("That expense no longer exists.");
        }
        expenses.remove(index);
    }

    public List<Expense> getExpenses() {
        return Collections.unmodifiableList(expenses);
    }
}
