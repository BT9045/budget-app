package budget;

import java.io.IOException;

/** Where user data is saved. Implementations decide how (files, database, ...). */
public interface DataStore {

    /** Saves the user's income and expenses, replacing anything saved before. */
    void save(User user) throws IOException;

    /** Loads a user by username, or returns null if that user has no saved data. */
    User load(String username) throws IOException;

    boolean exists(String username);
}
