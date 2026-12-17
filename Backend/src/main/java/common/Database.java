package common;

import java.sql.*;
import javax.servlet.ServletContext;

public final class Database {
    private Database() {}

    public interface Work<T> {
        T run(Connection db) throws SQLException;
    }

    public static <T> T transaction(ServletContext context, Work<T> work) throws SQLException {
        String url = context.getInitParameter("DB_URL") + context.getInitParameter("DB_NAME")
            + "?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Tokyo&characterEncoding=UTF-8";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(e);
        }
        try (Connection db = DriverManager.getConnection(url,
                context.getInitParameter("DB_USER"), context.getInitParameter("DB_PASS"))) {
            db.setAutoCommit(false);
            try {
                T result = work.run(db);
                db.commit();
                return result;
            } catch (SQLException | RuntimeException e) {
                db.rollback();
                throw e;
            }
        }
    }
}
