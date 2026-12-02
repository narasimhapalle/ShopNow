package com.shopnow.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Establishes JDBC connections to the MySQL shopnow_db database.
 * Reads DB_URL, DB_USERNAME, DB_PASSWORD, and DB_DRIVER from environment variables
 * first, falling back to src/main/resources/db.properties for local development.
 */
public final class DBConnection {

    private static final Properties PROPS = new Properties();

    static {
        try {
            try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (in != null) {
                    PROPS.load(in);
                }
            }
            String driver = getConfig("DB_DRIVER", "db.driver", "com.mysql.cj.jdbc.Driver");
            Class.forName(driver);
        } catch (IOException | ClassNotFoundException e) {
            throw new ExceptionInInitializerError("Failed to initialize database configuration: " + e.getMessage());
        }
    }

    private DBConnection() {
        // Utility class
    }

    /**
     * Opens and returns a new JDBC Connection to MySQL.
     * Callers must close the connection using try-with-resources.
     */
    public static Connection getConnection() throws SQLException {
        String url = getConfig("DB_URL", "db.url", null);
        String user = getConfig("DB_USERNAME", "db.username", null);
        String password = getConfig("DB_PASSWORD", "db.password", null);

        if (url == null || user == null || password == null) {
            throw new SQLException(
                    "Database configuration missing. Set DB_URL/DB_USERNAME/DB_PASSWORD or configure db.properties.");
        }
        return DriverManager.getConnection(url, user, password);
    }

    private static String getConfig(String envKey, String propKey, String defaultValue) {
        String envVal = System.getenv(envKey);
        if (envVal != null && !envVal.trim().isEmpty()) {
            return envVal.trim();
        }
        String propVal = PROPS.getProperty(propKey);
        if (propVal != null && !propVal.trim().isEmpty()) {
            return propVal.trim();
        }
        return defaultValue;
    }
}
