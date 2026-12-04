
package com.taskflow.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

import io.github.cdimascio.dotenv.Dotenv;

public class PostgreSQLConfig {

    private static final Dotenv dotenv = Dotenv.configure()
            .directory("C:/Users/hp/Downloads/To-Do-List/TASKFLOW-REST")
            .ignoreIfMissing()
            .load();

    private static final String URL =
            "jdbc:postgresql://localhost:5432/taskflow";

    private static final String USER =
            dotenv.get("PG_USER");

    private static final String PASSWORD =
            dotenv.get("PG_PASSWORD");

    public static Connection getConnection() throws SQLException {

        if (USER == null || PASSWORD == null) {
            throw new IllegalStateException(
                    "PG_USER or PG_PASSWORD is missing from .env"
            );
        }

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("PostgreSQL JDBC Driver not found", e);
        }

        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
