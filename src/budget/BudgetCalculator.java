package budget;

import java.util.ArrayList;
import java.util.List;

/**
 * Budget calculations for one user under one budgeting method. It does no input,
 * output, or saving, so the console app and the JSP pages can both use it.
 */
public class BudgetCalculator {
    private static final double WARNING_THRESHOLD = 0.90;
    private static final double EPSILON = 0.005; // half a cent, avoids floating-point surprises

    private final User user;
    private final BudgetMethod method;

    public BudgetCalculator(User user, BudgetMethod method) {
        if (user == null || method == null) {
            throw new IllegalArgumentException("User and budget method are required.");
        }
        if (user.getIncome() <= 0) {
            throw new IllegalStateException("Income must be set before a budget can be calculated.");
        }
        this.user = user;
        this.method = method;
    }

    public BudgetMethod getMethod() { return method; }

    public double getIncome() { return user.getIncome(); }

    /** Recommended dollar amount for the category. */
    public double getBudget(Category category) {
        return method.getBudget(user.getIncome(), category);
    }

    public void addExpense(String description, double amount, Category category) {
        user.addExpense(new Expense(description, amount, category));
    }

    public void removeExpense(int index) {
        user.removeExpense(index);
    }

    public List<Expense> getExpenses() { return user.getExpenses(); }

    public List<Expense> getExpenses(Category category) {
        List<Expense> result = new ArrayList<>();
        for (Expense e : user.getExpenses()) {
            if (e.getCategory() == category) result.add(e);
        }
        return result;
    }

    /** Total entered for the category: money spent, or money saved/paid toward debt. */
    public double getTotal(Category category) {
        double total = 0;
        for (Expense e : user.getExpenses()) {
            if (e.getCategory() == category) total += e.getAmount();
        }
        return total;
    }

    /** Budget minus total (for Savings, this is how much is still left to save). */
    public double getRemaining(Category category) {
        return getBudget(category) - getTotal(category);
    }

    /** Fraction of the category's budget used (1.0 means 100%). */
    public double getPercentUsed(Category category) {
        return getTotal(category) / getBudget(category);
    }

    /** Needs plus Wants. Savings is not counted as spending. */
    public double getTotalSpent() {
        return getTotal(Category.NEEDS) + getTotal(Category.WANTS);
    }

    public double getTotalSaved() {
        return getTotal(Category.SAVINGS);
    }

    /** Income not yet assigned to spending or saving. */
    public double getUnallocated() {
        return getIncome() - getTotalSpent() - getTotalSaved();
    }

    public BudgetStatus getStatus(Category category) {
        double total = getTotal(category);
        double budget = getBudget(category);
        if (category == Category.SAVINGS) {
            return total >= budget - EPSILON ? BudgetStatus.GOAL_MET : BudgetStatus.SHORT_OF_GOAL;
        }
        if (total > budget + EPSILON) return BudgetStatus.OVER_BUDGET;
        if (getPercentUsed(category) >= WARNING_THRESHOLD) return BudgetStatus.WARNING;
        return BudgetStatus.ON_TRACK;
    }

    /** A sentence describing the status, ready to show the user. */
    public String getStatusMessage(Category category) {
        double diff = getTotal(category) - getBudget(category);
        switch (getStatus(category)) {
            case OVER_BUDGET:   return "Over budget by " + Money.format(diff);
            case WARNING:       return "Warning: 90% or more of this budget is used";
            case GOAL_MET:      return diff > EPSILON ? "Goal met (" + Money.format(diff) + " over goal)" : "Goal met";
            case SHORT_OF_GOAL: return "Short of goal by " + Money.format(-diff);
            default:            return "On track";
        }
    }
}
