package budget;

/** One expense (or savings/debt payment) assigned to a category. Immutable. */
public class Expense {
    public static final int MAX_DESCRIPTION = 100;
    public static final double MAX_AMOUNT = 1_000_000_000;

    private final String description;
    private final double amount;
    private final Category category;

    public Expense(String description, double amount, Category category) {
        if (description == null || description.trim().isEmpty()) {
            throw new IllegalArgumentException("Description cannot be blank.");
        }
        // Collapse tabs/newlines/extra spaces so the saved file format stays intact.
        String cleaned = description.trim().replaceAll("\\s+", " ");
        if (cleaned.length() > MAX_DESCRIPTION) {
            throw new IllegalArgumentException("Description must be " + MAX_DESCRIPTION + " characters or fewer.");
        }
        if (Double.isNaN(amount) || Double.isInfinite(amount) || amount <= 0 || amount > MAX_AMOUNT) {
            throw new IllegalArgumentException("Amount must be greater than zero.");
        }
        if (category == null) {
            throw new IllegalArgumentException("Category is required.");
        }
        this.description = cleaned;
        this.amount = amount;
        this.category = category;
    }

    public String getDescription() { return description; }

    public double getAmount() { return amount; }

    public Category getCategory() { return category; }
}
