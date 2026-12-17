package deviceToken;

import common.Database;
import common.DeviceTokens;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import org.json.JSONObject;

@WebServlet("/API/deviceToken")
public class DeviceTokenServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        doPost(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        res.setContentType("application/json; charset=UTF-8");
        res.setHeader("Cache-Control", "no-store");
        String hash = req.getParameter("ssohash");
        String token = req.getParameter("deviceToken");
        boolean ok = false;
        if (hash != null && !hash.isBlank() && token != null && !token.isBlank()) {
            try {
                ok = Database.transaction(getServletContext(), db -> DeviceTokens.register(db, hash, token));
            } catch (SQLException e) {
                res.setStatus(500);
                log("Device token update failed", e);
            }
        }
        res.getWriter().write(new JSONObject().put("success", ok)
            .put("message", ok ? "Token registered" : "Token registration failed").toString());
    }
}
