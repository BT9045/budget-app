package budget;

/** The 50/30/20 rule: 50% needs, 30% wants, 20% savings and debt repayment. */
public class FiftyThirtyTwentyMethod extends BudgetMethod {

    @Override
    public String getName() { return "50/30/20"; }

    @Override
    public String getDescription() {
        return "50% of take-home income for needs, 30% for wants, and 20% for savings and debt repayment.";
    }

    @Override
    public double getPercent(Category category) {
        switch (category) {
            case NEEDS:   return 0.50;
            case WANTS:   return 0.30;
            case SAVINGS: return 0.20;
            default: throw new IllegalArgumentException("Unknown category: " + category);
        }
    }
}
