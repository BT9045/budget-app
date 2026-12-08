package budget;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

/**
 * Saves each user to their own text file, named after the (validated) username.
 *
 * File format:
 *   username=alice
 *   income=3000.0
 *   expense TAB CATEGORY TAB amount TAB description   (one line per expense)
 */
public class FileDataStore implements DataStore {
    private final Path directory;

    public FileDataStore(Path directory) throws IOException {
        this.directory = directory;
        Files.createDirectories(directory);
    }

    /** The "budget.data.dir" system property if set, otherwise ~/budget-app-data. */
    public static Path defaultDirectory() {
        String custom = System.getProperty("budget.data.dir");
        if (custom != null && !custom.trim().isEmpty()) {
            return Paths.get(custom.trim());
        }
        return Paths.get(System.getProperty("user.home"), "budget-app-data");
    }

    public Path getDirectory() { return directory; }

    private Path fileFor(String username) {
        // The username pattern allows only letters, digits, - and _, so it cannot escape the folder.
        if (!User.isValidUsername(username)) {
            throw new IllegalArgumentException("Invalid username.");
        }
        return directory.resolve(User.normalizeUsername(username) + ".txt");
    }

    @Override
    public synchronized boolean exists(String username) {
        return Files.exists(fileFor(username));
    }

    @Override
    public synchronized void save(User user) throws IOException {
        Path target = fileFor(user.getUsername());
        List<String> lines = new ArrayList<>();
        lines.add("username=" + user.getUsername());
        lines.add("income=" + user.getIncome());
        for (Expense e : user.getExpenses()) {
            lines.add("expense\t" + e.getCategory().name() + "\t" + e.getAmount() + "\t" + e.getDescription());
        }
        // Write to a temp file first so a crash cannot leave a half-written data file.
        Path temp = directory.resolve(user.getUsername() + ".txt.tmp");
        Files.write(temp, lines, StandardCharsets.UTF_8);
        Files.move(temp, target, StandardCopyOption.REPLACE_EXISTING);
    }

    @Override
    public synchronized User load(String username) throws IOException {
        Path file = fileFor(username);
        if (!Files.exists(file)) {
            return null;
        }
        List<String> lines = Files.readAllLines(file, StandardCharsets.UTF_8);
        User user = null;
        try {
            for (String line : lines) {
                if (line.trim().isEmpty()) continue;
                if (line.startsWith("username=")) {
                    user = new User(line.substring("username=".length()));
                } else if (line.startsWith("income=") && user != null) {
                    double income = Double.parseDouble(line.substring("income=".length()));
                    if (income > 0) user.setIncome(income);
                } else if (line.startsWith("expense\t") && user != null) {
                    String[] parts = line.split("\t", 4);
                    if (parts.length != 4) throw new IllegalArgumentException("bad expense line");
                    user.addExpense(new Expense(parts[3], Double.parseDouble(parts[2]), Category.valueOf(parts[1])));
                } else {
                    throw new IllegalArgumentException("unexpected line");
                }
            }
        } catch (IllegalArgumentException e) { // includes NumberFormatException
            throw new IOException("The saved data for '" + username + "' is damaged (" + e.getMessage() + ").", e);
        }
        if (user == null || !user.getUsername().equals(User.normalizeUsername(username))) {
            throw new IOException("The saved data for '" + username + "' is damaged (wrong or missing username).");
        }
        return user;
    }
}
