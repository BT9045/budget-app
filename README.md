# 50/30/20 Budget App

A Java budgeting application based on the **50/30/20 rule**: after-tax monthly income is split into **50% needs**, **30% wants**, and **20% savings and debt repayment**. Each user has their own saved budget, and the interface is a set of JSP pages.

## Features
- Sign in with a username; each user's income and expenses are saved to their own file
- Automatic 50/30/20 budget from monthly take-home income
- Add and remove individual expenses (category, description, amount)
- Per-category total, remaining balance, percent used, and a progress bar
- Warnings at 90% of a budget and when a category goes over budget
- Savings is reported as "goal met" or "short of goal" (saving more is good)
- Input validation on every form

## What you need
- Java JDK 11 or newer
- Apache Tomcat 9 or 10 (any servlet container that runs JSP should work)

## How to run it
1. **Compile** the Java classes. From the project root:
   - Mac / Linux: `javac --release 11 -d webapp/WEB-INF/classes src/budget/*.java`
   - Windows: `javac --release 11 -d webapp\WEB-INF\classes src\budget\*.java`
2. **Deploy:** copy the whole `webapp` folder into Tomcat's `webapps` directory and rename it `budget-app`.
3. **Start Tomcat** and open **http://localhost:8080/budget-app/**

## How to use it
1. **Sign in:** type a username (3-20 letters, numbers, `-` or `_`). A new name creates a new account; an existing name opens that user's saved budget. Usernames are not case-sensitive. There is no password, so this is meant for a class project, not for real financial data.
2. **Set your income:** enter your monthly take-home pay (after taxes). The budget table appears right away.
3. **Add expenses:** choose a category, describe the expense, and enter the amount. Put savings deposits and debt payments under **Savings & Debt**.
4. **Read the table:** each row shows the budget, amount used, what remains, a progress bar, and a status (on track, warning, over budget, goal met, or short of goal).
5. **Remove a mistake:** use the **Remove** button next to any expense.
6. **Log out** when finished. Your data stays saved.

## Where data is saved
Each user gets a text file, such as `alice.txt`, in a folder named `budget-app-data` inside the home directory of the account running Tomcat. To use a different folder, start Tomcat with `-Dbudget.data.dir=/path/to/folder`.

## Project structure
```
src/budget/
  Category.java                  enum: NEEDS, WANTS, SAVINGS
  BudgetStatus.java              enum: ON_TRACK, WARNING, OVER_BUDGET, GOAL_MET, SHORT_OF_GOAL
  Expense.java                   one validated expense
  User.java                      username, income, and list of expenses
  BudgetMethod.java              abstract class: how a method splits income
  FiftyThirtyTwentyMethod.java   the 50/30/20 percentages
  BudgetCalculator.java          totals, remaining amounts, and statuses
  DataStore.java                 interface: save/load users
  FileDataStore.java             saves each user to their own file
  Money.java                     parse and format dollar amounts
  HtmlUtil.java                  escapes text shown on web pages
webapp/
  index.jsp                      sign-in page
  dashboard.jsp                  budget, expenses, and forms
```

## Project requirements checklist
| Requirement | Where |
|---|---|
| At least 5 classes | `Expense`, `User`, `BudgetCalculator`, `FileDataStore`, `FiftyThirtyTwentyMethod`, `BudgetMethod`, and more |
| Abstract class or interface | `BudgetMethod` (abstract class) and `DataStore` (interface) |
| Enum | `Category` and `BudgetStatus` |
| JSP user interface | `webapp/index.jsp`, `webapp/dashboard.jsp` |
| Saves each user's data | `FileDataStore`, one file per user |
| Documentation | this README |

## Author
Belay Tekle-wold - SDEV200, Ivy Tech Community College
