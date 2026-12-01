package main;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import core.CampaignService;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public final class PostgresStore {
    // One statement reads all relations at the same PostgreSQL snapshot.
    private static final String SNAPSHOT = """
            SELECT json_strip_nulls(json_build_object(
                'clients', ARRAY(SELECT r FROM clients r ORDER BY id),
                'orders', ARRAY(SELECT r FROM orders r ORDER BY id),
                'employees', ARRAY(SELECT r FROM employees r ORDER BY id),
                'order_members', ARRAY(SELECT r FROM order_members r ORDER BY order_id, employee_id),
                'stages', ARRAY(SELECT r FROM stages r ORDER BY id),
                'tasks', ARRAY(SELECT r FROM tasks r ORDER BY id),
                'materials', ARRAY(SELECT r FROM materials r ORDER BY id),
                'material_versions', ARRAY(SELECT r FROM material_versions r ORDER BY id),
                'task_materials', ARRAY(SELECT r FROM task_materials r ORDER BY task_id, material_id),
                'approvals', ARRAY(SELECT r FROM approvals r ORDER BY id),
                'comments', ARRAY(SELECT r FROM comments r ORDER BY id)
            ))
            """;

    private Connection connect() throws SQLException {
        String url = System.getenv("AGENCY_DB_URL");
        if (url == null || !url.startsWith("jdbc:postgresql:")) {
            throw new IllegalArgumentException("задайте AGENCY_DB_URL для PostgreSQL");
        }
        Properties properties = new Properties();
        String user = System.getenv("PGUSER");
        String password = System.getenv("PGPASSWORD");
        if (user != null) properties.setProperty("user", user);
        if (password != null) properties.setProperty("password", password);
        return DriverManager.getConnection(url, properties);
    }

    public JsonObject read() throws SQLException {
        try (var db = connect()) {
            return read(db);
        }
    }

    private JsonObject read(Connection db) throws SQLException {
        try (var query = db.prepareStatement(SNAPSHOT); var rows = query.executeQuery()) {
            rows.next();
            return JsonParser.parseString(rows.getString(1)).getAsJsonObject();
        }
    }

    public void submit(String stageId) throws SQLException {
        try (var db = connect()) {
            db.setTransactionIsolation(Connection.TRANSACTION_SERIALIZABLE);
            db.setAutoCommit(false);
            try {
                var data = JsonDataSource.decode(read(db));
                CampaignService.standard(data).requireSubmittable(stageId);
                try (var update = db.prepareStatement(
                        "UPDATE stages SET status = 'review' WHERE id = ? AND status IN ('planned','in_progress')")) {
                    update.setString(1, stageId);
                    if (update.executeUpdate() != 1) {
                        throw new IllegalArgumentException("этап уже передан на согласование");
                    }
                }
                db.commit();
            } catch (SQLException | RuntimeException failure) {
                db.rollback();
                throw failure;
            }
        }
    }
}
