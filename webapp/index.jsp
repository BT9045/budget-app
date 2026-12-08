<%@ page contentType="text/html;charset=UTF-8" language="java" import="budget.*,java.io.IOException" %>
<%
    request.setCharacterEncoding("UTF-8");

    // Already signed in? Go straight to the dashboard.
    if (session.getAttribute("username") != null) {
        response.sendRedirect("dashboard.jsp");
        return;
    }

    String error = null;
    String typedName = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        typedName = request.getParameter("username") == null ? "" : request.getParameter("username").trim();
        if (!User.isValidUsername(typedName)) {
            error = "Username must be 3-20 characters: letters, numbers, hyphen or underscore.";
        } else {
            try {
                DataStore store = (DataStore) application.getAttribute("dataStore");
                if (store == null) {
                    store = new FileDataStore(FileDataStore.defaultDirectory());
                    application.setAttribute("dataStore", store);
                }
                User user = store.load(typedName);
                if (user == null) {
                    user = new User(typedName);
                    store.save(user);
                    session.setAttribute("flash", "Welcome! Your account was created. Start by entering your monthly income.");
                } else {
                    session.setAttribute("flash", "Welcome back, " + user.getUsername() + "!");
                }
                session.setAttribute("username", user.getUsername());
                response.sendRedirect("dashboard.jsp");
                return;
            } catch (IOException e) {
                error = "Could not read or save your data: " + e.getMessage();
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>50/30/20 Budget App - Sign in</title>
    <style>
* { box-sizing: border-box; }
body { margin: 0; font-family: system-ui, -apple-system, "Segoe UI", Arial, sans-serif; background: #f3f5f8; color: #1f2933; }
.wrap { max-width: 880px; margin: 0 auto; padding: 20px 16px 48px; }
h1 { margin: 0 0 8px; font-size: 1.6rem; }
.card { background: #fff; border-radius: 10px; padding: 18px; box-shadow: 0 1px 3px rgba(0,0,0,.1); }
.card.narrow { max-width: 420px; margin: 60px auto; }
label { display: block; font-weight: 600; margin: 10px 0 4px; }
input[type=text] { width: 100%; padding: 9px 10px; font-size: 1rem; border: 1px solid #c3ccd6; border-radius: 6px; }
button { padding: 9px 16px; font-size: 1rem; border: 0; border-radius: 6px; background: #2563eb; color: #fff; cursor: pointer; margin-top: 12px; }
.msg { padding: 10px 14px; border-radius: 6px; margin-bottom: 14px; }
.msg.err { background: #fee2e2; color: #7f1d1d; }
.hint { color: #52606d; font-size: .9rem; }
    </style>
</head>
<body>
<div class="wrap">
    <div class="card narrow">
        <h1>50/30/20 Budget App</h1>
        <p class="hint">Enter a username to open your budget. A new username creates a new account.</p>
        <% if (error != null) { %>
            <div class="msg err"><%= HtmlUtil.escape(error) %></div>
        <% } %>
        <form method="post" action="index.jsp">
            <label for="username">Username</label>
            <input type="text" id="username" name="username" maxlength="20" required autofocus
                   value="<%= HtmlUtil.escape(typedName) %>">
            <p class="hint">3-20 letters, numbers, hyphens or underscores.</p>
            <button type="submit">Continue</button>
        </form>
    </div>
</div>
</body>
</html>
