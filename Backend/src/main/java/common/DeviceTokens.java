package common;

import java.sql.*;
import java.util.LinkedHashSet;
import java.util.Set;
import org.json.JSONArray;

public final class DeviceTokens {
    private DeviceTokens() {}

    public static Set<String> read(String json) {
        Set<String> tokens = new LinkedHashSet<>();
        if (json != null) {
            for (Object item : new JSONArray(json)) {
                if (item instanceof String token && !token.isBlank()) tokens.add(token);
            }
        }
        return tokens;
    }

    // 同じ端末でアカウントを切り替えた場合も、他の端末の登録は維持する。
    public static boolean register(Connection db, String hash, String token) throws SQLException {
        String query = "SELECT uid, ssohash = ? AS target, deviceToken FROM user "
            + "WHERE ssohash = ? OR JSON_CONTAINS(deviceToken, JSON_QUOTE(?)) ORDER BY uid FOR UPDATE";
        int owner = 0;
        var rows = new java.util.LinkedHashMap<Integer, Set<String>>();
        try (PreparedStatement ps = db.prepareStatement(query)) {
            ps.setString(1, hash);
            ps.setString(2, hash);
            ps.setString(3, token);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int uid = rs.getInt("uid");
                    if (rs.getBoolean("target")) owner = uid;
                    rows.put(uid, read(rs.getString("deviceToken")));
                }
            }
        }
        if (owner == 0) return false;
        try (PreparedStatement ps = db.prepareStatement("UPDATE user SET deviceToken=? WHERE uid=?")) {
            for (var row : rows.entrySet()) {
                var tokens = row.getValue();
                if (row.getKey() == owner) tokens.add(token);
                else tokens.remove(token);
                ps.setString(1, new JSONArray(tokens).toString());
                ps.setInt(2, row.getKey());
                ps.addBatch();
            }
            ps.executeBatch();
        }
        return true;
    }
}
