package budget;

/** Where a category stands relative to its budget. */
public enum BudgetStatus {
    ON_TRACK,       // Needs/Wants: under 90% of budget used
    WARNING,        // Needs/Wants: 90% or more used, but not over
    OVER_BUDGET,    // Needs/Wants: spent more than the budget
    GOAL_MET,       // Savings: reached or passed the goal
    SHORT_OF_GOAL   // Savings: has not reached the goal yet
}
