package edit_profile;

import common.Database;
import common.DeviceTokens;
import java.io.IOException;
import java.sql.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import org.json.JSONObject;

@WebServlet("/API/edit_profile")
public class edit_profile extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        res.setContentType("application/json; charset=UTF-8");
        String hash = req.getParameter("ssohash");
        String id = req.getParameter("id");
        String name = req.getParameter("displayname");
        String token = req.getParameter("deviceToken");
        String icon = req.getParameter("icon");
        String profile = req.getParameter("profile");
        JSONObject result = new JSONObject().put("success", false);
        if (hash == null || hash.isBlank() || id == null || id.isBlank() || name == null || name.isBlank()) {
            res.setStatus(400);
            result.put("message", "ssohash, id and displayname are required");
        } else {
            try {
                boolean saved = Database.transaction(getServletContext(), db -> {
                    boolean existing;
                    try (PreparedStatement ps = db.prepareStatement("SELECT id FROM user WHERE ssohash=? FOR UPDATE")) {
                        ps.setString(1, hash);
                        try (ResultSet rs = ps.executeQuery()) {
                            existing = rs.next();
                            // 登録済みの ID は変更しない。
                            if (existing && !id.equals(rs.getString(1))) return false;
                        }
                    }
                    String sql = existing
                        ? "UPDATE user SET displayname=?,icon=?,profile=? WHERE ssohash=? AND id=?"
                        : "INSERT INTO user(displayname,icon,profile,ssohash,id) VALUES (?,?,?,?,?)";
                    try (PreparedStatement ps = db.prepareStatement(sql)) {
                        ps.setString(1, name);
                        ps.setString(2, icon == null || icon.isBlank() ? "https://cat.rs6apps.com/images/defaultIcon.jpg" : icon);
                        ps.setString(3, profile);
                        ps.setString(4, hash);
                        ps.setString(5, id);
                        ps.executeUpdate();
                    }
                    if (token != null && !token.isBlank() && !DeviceTokens.register(db, hash, token)) {
                        throw new SQLException("Profile missing during token registration");
                    }
                    return true;
                });
                if (!saved) res.setStatus(409);
                result.put("success", saved).put("message", saved ? "Profile saved" : "Account ID conflict");
            } catch (SQLException e) {
                boolean duplicate = e.getErrorCode() == 1062;
                res.setStatus(duplicate ? 409 : 500);
                result.put("message", duplicate ? "Account ID conflict" : "Profile save failed");
                if (!duplicate) log("Profile save failed", e);
            }
        }
        res.getWriter().write(result.toString());
    }
}
