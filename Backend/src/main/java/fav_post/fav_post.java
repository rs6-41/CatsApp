package fav_post;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import common.Database;
import common.DeviceTokens;
import java.util.*;
import org.json.JSONArray;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;

import com.google.auth.oauth2.GoogleCredentials;
// Firebase Admin SDK
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;

/**
 * Servlet implementation class fav_post
 */
@WebServlet("/API/fav_post")
public class fav_post extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        req.setCharacterEncoding("UTF-8");
        res.setContentType("application/json; charset=UTF-8");
        res.setHeader("Cache-Control", "no-store");
        String post = req.getParameter("postID");
        String actor = req.getParameter("userID");
        boolean cancel = Boolean.parseBoolean(req.getParameter("cancel"));
        JSONObject result = new JSONObject().put("success", false);
        if (post == null || post.isBlank() || actor == null || actor.isBlank()) {
            result.put("message", "postID and userID are required");
        } else {
            try {
                Set<String> tokens = Database.transaction(getServletContext(), db -> change(db, post, actor, cancel));
                if (tokens == null) {
                    result.put("message", "Post does not exist.");
                } else {
                    result.put("success", true).put("message", cancel ? "Favorite cancelled" : "Favorite saved");
                    if (!tokens.isEmpty()) notifyDevices(tokens, actor, post);
                }
            } catch (SQLException e) {
                log("Favorite update failed", e);
                result.put("message", "Internal server error.");
            }
        }
        res.getWriter().write(result.toString());
    }

    // 投稿をロックし、同時リクエストでも追加と通知を一度だけ記録する。
    private Set<String> change(Connection db, String post, String actor, boolean cancel) throws SQLException {
        String owner;
        Set<String> favorites = new LinkedHashSet<>();
        int originalSize;
        try (PreparedStatement ps = db.prepareStatement("SELECT id,favorite FROM post WHERE postID=? FOR UPDATE")) {
            ps.setString(1, post);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                owner = rs.getString("id");
                JSONArray items = new JSONArray(rs.getString("favorite"));
                originalSize = items.length();
                for (int i = 0; i < originalSize; i++) favorites.add(items.getString(i));
            }
        }
        boolean changed = cancel ? favorites.remove(actor) : favorites.add(actor);
        if (changed || favorites.size() != originalSize) {
            try (PreparedStatement ps = db.prepareStatement("UPDATE post SET favorite=? WHERE postID=?")) {
                ps.setString(1, new JSONArray(favorites).toString());
                ps.setString(2, post);
                ps.executeUpdate();
            }
        }
        if (!changed || cancel) return Set.of();
        try (PreparedStatement ps = db.prepareStatement(
                "INSERT INTO notification (id,type,postid,sender,readed) VALUES (?,'fav',?,?,0)")) {
            ps.setString(1, owner);
            ps.setString(2, post);
            ps.setString(3, actor);
            ps.executeUpdate();
        }
        try (PreparedStatement ps = db.prepareStatement("SELECT deviceToken FROM user WHERE id=?")) {
            ps.setString(1, owner);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? DeviceTokens.read(rs.getString(1)) : Set.of();
            }
        }
    }

    private synchronized boolean firebaseReady() throws IOException {
        if (!FirebaseApp.getApps().isEmpty()) return true;
        try (InputStream key = getServletContext().getResourceAsStream("/WEB-INF/firebase-service-account.json")) {
            if (key == null) return false;
            FirebaseApp.initializeApp(FirebaseOptions.builder()
                .setCredentials(GoogleCredentials.fromStream(key)).build());
            return true;
        }
    }

    // DB のコミット後に送信し、未設定・送信失敗はいいねの結果に影響させない。
    private void notifyDevices(Set<String> tokens, String actor, String post) {
        try {
            if (!firebaseReady()) return;
        } catch (IOException | RuntimeException e) {
            log("Firebase initialization failed");
            return;
        }
        for (String token : tokens) {
            try {
                Message message = Message.builder().setToken(token).putData("postID", post)
                    .setNotification(Notification.builder().setTitle("CatsApp")
                        .setBody(actor + "さんがあなたの投稿にいいねしました").build()).build();
                FirebaseMessaging.getInstance().send(message);
            } catch (Exception e) {
                log("Push delivery failed");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        doGet(req, res);
    }
}
