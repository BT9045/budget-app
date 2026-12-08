package budget;

/**
 * A budgeting method decides what share of income each category should get.
 * Subclasses supply the percentages; the dollar calculation is shared.
 */
public abstract class BudgetMethod {

    public abstract String getName();

    public abstract String getDescription();

    /** Fraction of income (0.0 to 1.0) recommended for the category. */
    public abstract double getPercent(Category category);

    public double getBudget(double income, Category category) {
        return income * getPercent(category);
    }
}
