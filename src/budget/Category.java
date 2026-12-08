package budget;

/** The three budget categories used by the 50/30/20 method. */
public enum Category {
    NEEDS("Needs"),
    WANTS("Wants"),
    SAVINGS("Savings & Debt");

    private final String label;

    Category(String label) {
        this.label = label;
    }

    public String getLabel() { return label; }
}
