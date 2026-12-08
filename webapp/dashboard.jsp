<%@ page contentType="text/html;charset=UTF-8" language="java" import="budget.*,java.io.IOException,java.util.List" %>
<%
    request.setCharacterEncoding("UTF-8");

    String username = (String) session.getAttribute("username");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    boolean isPost = "POST".equalsIgnoreCase(request.getMethod());
    String action = request.getParameter("action");

    // Logging out works even if the user's data cannot be read.
    if (isPost && "logout".equals(action)) {
        session.invalidate();
        response.sendRedirect("index.jsp");
        return;
    }

    DataStore store = (DataStore) application.getAttribute("dataStore");
    if (store == null) {
        store = new FileDataStore(FileDataStore.defaultDirectory());
        application.setAttribute("dataStore", store);
    }

    User user = null;
    String fatal = null;
    try {
        user = store.load(username);
    } catch (IOException e) {
        fatal = "Could not read your data: " + e.getMessage();
    }
    if (user == null && fatal == null) {
        session.invalidate();
        response.sendRedirect("index.jsp");
        return;
    }

    String error = null;
    String message = (String) session.getAttribute("flash");
    session.removeAttribute("flash");

    if (user != null && isPost) {
        try {
            String done = null;
            if ("income".equals(action)) {
                user.setIncome(Money.parse(request.getParameter("income")));
                done = "Income saved.";
            } else if ("add".equals(action)) {
                Category cat = Category.valueOf(request.getParameter("category"));
                Expense expense = new Expense(request.getParameter("description"),
                        Money.parse(request.getParameter("amount")), cat);
                user.addExpense(expense);
                done = "Added " + Money.format(expense.getAmount()) + " to " + cat.getLabel() + ".";
            } else if ("remove".equals(action)) {
                user.removeExpense(Integer.parseInt(request.getParameter("index")));
                done = "Expense removed.";
            }
            if (done != null) {
                store.save(user);
                session.setAttribute("flash", done);
                response.sendRedirect("dashboard.jsp");
                return;
            }
        } catch (IOException e) {
            error = "Could not save your data: " + e.getMessage();
        } catch (IllegalArgumentException e) { // includes NumberFormatException
            error = e.getMessage();
        } catch (NullPointerException e) {
            error = "Please fill in every field.";
        }
    }

    BudgetCalculator calc = null;
    if (user != null && user.getIncome() > 0) {
        calc = new BudgetCalculator(user, new FiftyThirtyTwentyMethod());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>50/30/20 Budget App</title>
    <style>
* { box-sizing: border-box; }
body { margin: 0; font-family: system-ui, -apple-system, "Segoe UI", Arial, sans-serif; background: #f3f5f8; color: #1f2933; }
.wrap { max-width: 880px; margin: 0 auto; padding: 20px 16px 48px; }
header.top { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; margin-bottom: 16px; }
h1 { margin: 0; font-size: 1.6rem; }
h2 { margin: 0 0 12px; font-size: 1.15rem; }
.card { background: #fff; border-radius: 10px; padding: 18px; margin-bottom: 16px; box-shadow: 0 1px 3px rgba(0,0,0,.1); }
.card.narrow { max-width: 420px; margin: 60px auto; }
label { display: block; font-weight: 600; margin: 10px 0 4px; }
input[type=text], select { width: 100%; padding: 9px 10px; font-size: 1rem; border: 1px solid #c3ccd6; border-radius: 6px; background: #fff; }
button { padding: 9px 16px; font-size: 1rem; border: 0; border-radius: 6px; background: #2563eb; color: #fff; cursor: pointer; margin-top: 12px; }
button:hover { background: #1d4ed8; }
button.link { background: none; color: #2563eb; padding: 0; margin: 0; text-decoration: underline; }
button.danger { background: #dc2626; padding: 5px 10px; margin: 0; font-size: .85rem; }
.msg { padding: 10px 14px; border-radius: 6px; margin-bottom: 14px; }
.msg.ok { background: #dcfce7; color: #14532d; }
.msg.err { background: #fee2e2; color: #7f1d1d; }
.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 12px; }
.stat { background: #f3f5f8; border-radius: 8px; padding: 10px 12px; }
.stat span { display: block; font-size: .8rem; color: #52606d; }
.stat strong { font-size: 1.2rem; }
table { width: 100%; border-collapse: collapse; }
th, td { text-align: left; padding: 8px 6px; border-bottom: 1px solid #e4e7eb; vertical-align: middle; }
th { font-size: .8rem; text-transform: uppercase; color: #52606d; }
td.num, th.num { text-align: right; }
.scroll { overflow-x: auto; }
.bar { background: #e4e7eb; border-radius: 999px; height: 10px; min-width: 90px; overflow: hidden; }
.fill { height: 100%; }
.fill.on-track, .fill.goal-met { background: #16a34a; }
.fill.warning { background: #f59e0b; }
.fill.over-budget { background: #dc2626; }
.fill.short-of-goal { background: #3b82f6; }
.badge { font-weight: 600; font-size: .9rem; }
.badge.on-track, .badge.goal-met { color: #15803d; }
.badge.warning { color: #b45309; }
.badge.over-budget { color: #b91c1c; }
.badge.short-of-goal { color: #1d4ed8; }
.row { display: grid; grid-template-columns: 1fr 2fr 1fr; gap: 12px; }
@media (max-width: 640px) { .row { grid-template-columns: 1fr; } }
.hint { color: #52606d; font-size: .9rem; }
form.inline { display: inline; margin: 0; }
    </style>
</head>
<body>
<div class="wrap">
    <header class="top">
        <h1>50/30/20 Budget</h1>
        <div>
            Signed in as <strong><%= HtmlUtil.escape(username) %></strong>
            <form class="inline" method="post" action="dashboard.jsp">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="link">Log out</button>
            </form>
        </div>
    </header>

    <% if (message != null) { %><div class="msg ok"><%= HtmlUtil.escape(message) %></div><% } %>
    <% if (error != null) { %><div class="msg err"><%= HtmlUtil.escape(error) %></div><% } %>
    <% if (fatal != null) { %><div class="msg err"><%= HtmlUtil.escape(fatal) %></div><% } %>

<% if (user != null && calc == null) { %>
    <div class="card">
        <h2>Set your monthly income</h2>
        <p class="hint">Enter your take-home pay (after taxes and deductions) for one month.</p>
        <form method="post" action="dashboard.jsp">
            <input type="hidden" name="action" value="income">
            <label for="income">Monthly take-home income ($)</label>
            <input type="text" id="income" name="income" inputmode="decimal" placeholder="3000" required autofocus>
            <button type="submit">Save income</button>
        </form>
    </div>
<% } else if (calc != null) { %>
    <div class="card">
        <h2>Summary</h2>
        <div class="stats">
            <div class="stat"><span>Monthly income</span><strong><%= Money.format(calc.getIncome()) %></strong></div>
            <div class="stat"><span>Spent (needs + wants)</span><strong><%= Money.format(calc.getTotalSpent()) %></strong></div>
            <div class="stat"><span>Saved / debt paid</span><strong><%= Money.format(calc.getTotalSaved()) %></strong></div>
            <div class="stat"><span>Unallocated</span><strong><%= Money.format(calc.getUnallocated()) %></strong></div>
        </div>
        <form method="post" action="dashboard.jsp">
            <input type="hidden" name="action" value="income">
            <label for="income">Change monthly income ($)</label>
            <input type="text" id="income" name="income" inputmode="decimal" placeholder="<%= HtmlUtil.escape(Money.format(calc.getIncome())) %>" required>
            <button type="submit">Update income</button>
        </form>
    </div>

    <div class="card">
        <h2>Your budget (<%= HtmlUtil.escape(calc.getMethod().getName()) %>)</h2>
        <div class="scroll">
        <table>
            <tr>
                <th>Category</th><th class="num">Budget</th><th class="num">Spent</th>
                <th class="num">Remaining</th><th>Used</th><th>Status</th>
            </tr>
            <% for (Category c : Category.values()) {
                   BudgetStatus status = calc.getStatus(c);
                   String css = status.name().toLowerCase().replace('_', '-');
                   int width = (int) Math.min(100, Math.round(calc.getPercentUsed(c) * 100));
            %>
            <tr>
                <td><strong><%= HtmlUtil.escape(c.getLabel()) %></strong>
                    <div class="hint"><%= Math.round(calc.getMethod().getPercent(c) * 100) %>% of income</div></td>
                <td class="num"><%= Money.format(calc.getBudget(c)) %></td>
                <td class="num"><%= Money.format(calc.getTotal(c)) %></td>
                <td class="num"><%= Money.format(calc.getRemaining(c)) %></td>
                <td><div class="bar"><div class="fill <%= css %>" style="width:<%= width %>%"></div></div>
                    <div class="hint"><%= Math.round(calc.getPercentUsed(c) * 100) %>%</div></td>
                <td><span class="badge <%= css %>"><%= HtmlUtil.escape(calc.getStatusMessage(c)) %></span></td>
            </tr>
            <% } %>
        </table>
        </div>
        <p class="hint"><%= HtmlUtil.escape(calc.getMethod().getDescription()) %>
            For Savings &amp; Debt, "remaining" is how much is still left to reach the goal.</p>
    </div>

    <div class="card">
        <h2>Add an expense</h2>
        <form method="post" action="dashboard.jsp">
            <input type="hidden" name="action" value="add">
            <div class="row">
                <div>
                    <label for="category">Category</label>
                    <select id="category" name="category">
                        <% for (Category c : Category.values()) { %>
                        <option value="<%= c.name() %>"><%= HtmlUtil.escape(c.getLabel()) %></option>
                        <% } %>
                    </select>
                </div>
                <div>
                    <label for="description">Description</label>
                    <input type="text" id="description" name="description" maxlength="100" required>
                </div>
                <div>
                    <label for="amount">Amount ($)</label>
                    <input type="text" id="amount" name="amount" inputmode="decimal" placeholder="25.00" required>
                </div>
            </div>
            <button type="submit">Add expense</button>
        </form>
    </div>

    <div class="card">
        <h2>Your expenses</h2>
        <% List<Expense> all = calc.getExpenses();
           if (all.isEmpty()) { %>
            <p class="hint">No expenses yet. Add one above.</p>
        <% } else { %>
        <div class="scroll">
        <table>
            <tr><th>Category</th><th>Description</th><th class="num">Amount</th><th></th></tr>
            <% for (int i = 0; i < all.size(); i++) {
                   Expense e = all.get(i); %>
            <tr>
                <td><%= HtmlUtil.escape(e.getCategory().getLabel()) %></td>
                <td><%= HtmlUtil.escape(e.getDescription()) %></td>
                <td class="num"><%= Money.format(e.getAmount()) %></td>
                <td class="num">
                    <form class="inline" method="post" action="dashboard.jsp">
                        <input type="hidden" name="action" value="remove">
                        <input type="hidden" name="index" value="<%= i %>">
                        <button type="submit" class="danger">Remove</button>
                    </form>
                </td>
            </tr>
            <% } %>
        </table>
        </div>
        <% } %>
    </div>
<% } %>
</div>
</body>
</html>
