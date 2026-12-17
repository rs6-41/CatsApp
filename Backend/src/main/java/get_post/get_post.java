package get_post;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/API/get_post")
public class get_post extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public get_post() {
        super();
    }

    // データ構造
    public static class TLData {
        public String id;
        public String postID;
        public String title;
        public String description;
        public JSONArray imageURL;
        public String date;
        public JSONArray favorite;
        public Boolean hidden;
        public int cattype;
        public Boolean ai;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        String DATABASE_NAME = getServletContext().getInitParameter("DB_NAME");
        String URL = getServletContext().getInitParameter("DB_URL") + DATABASE_NAME
                + "?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Tokyo&characterEncoding=UTF-8";
        String USER = getServletContext().getInitParameter("DB_USER");
        String PASS = getServletContext().getInitParameter("DB_PASS");

        String id = request.getParameter("id");
        String postID = request.getParameter("postID");
        String sortType = request.getParameter("sortType");
        String sortText = request.getParameter("sortText");

        JSONObject objRoot = new JSONObject();
        JSONArray datasArray = new JSONArray();

        var allowedColumns = java.util.Set.of("id", "postID", "title", "description", "favorite", "cattype");
        String[] sortColumns = sortType == null ? new String[0] : sortType.split(",");
        boolean validSortType = sortColumns.length > 0
            && java.util.Arrays.stream(sortColumns).allMatch(allowedColumns::contains);
        final String order = " ORDER BY date DESC, postID DESC";

        String sql;
        PreparedStatement pstmt;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(URL, USER, PASS)) {
                System.out.println("DB接続");

                // ===== postID 指定（最優先）=====
                if (postID != null && !postID.isEmpty()) {

                    sql = "SELECT id, postID, title, description, imageURL, date, favorite, hidden, cattype, ai "
                        + "FROM post WHERE postID = ?";
                    pstmt = con.prepareStatement(sql + order);
                    pstmt.setString(1, postID);

                // ===== 検索 =====
                } else if (validSortType && sortText != null && !sortText.isEmpty()) {

                    StringBuilder where = new StringBuilder();
                    for (int i = 0; i < sortColumns.length; i++) {
                        where.append(sortColumns[i]).append(" LIKE ?");
                        if (i < sortColumns.length - 1) {
                            where.append(" OR ");
                        }
                    }

                    sql = "SELECT id, postID, title, description, imageURL, date, favorite, hidden, cattype, ai "
                        + "FROM post WHERE " + where;

                    pstmt = con.prepareStatement(sql + order);
                    for (int i = 0; i < sortColumns.length; i++) {
                        pstmt.setString(i + 1, "%" + sortText + "%");
                    }

                // ===== id 指定 =====
                } else if (id != null && !id.isEmpty()) {

                    sql = "SELECT id, postID, title, description, imageURL, date, favorite, hidden, cattype, ai "
                        + "FROM post WHERE id = ?";
                    pstmt = con.prepareStatement(sql + order);
                    pstmt.setString(1, id);

                // ===== 全件 =====
                } else {

                    sql = "SELECT id, postID, title, description, imageURL, date, favorite, hidden, cattype, ai "
                        + "FROM post";
                    pstmt = con.prepareStatement(sql + order);
                }

                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        JSONObject tlObj = new JSONObject();

                        tlObj.put("id", rs.getString("id"));
                        tlObj.put("postID", rs.getString("postID"));
                        tlObj.put("title", rs.getString("title"));
                        tlObj.put("description", rs.getString("description"));

                        String imageURLsString = rs.getString("imageURL");
                        tlObj.put(
                            "imageURL",
                            (imageURLsString != null && !imageURLsString.isEmpty() && !imageURLsString.equals("[]"))
                                ? new JSONArray(imageURLsString)
                                : new JSONArray()
                        );

                        tlObj.put("date", rs.getString("date"));

                        String favoritesString = rs.getString("favorite");
                        tlObj.put(
                            "favorite",
                            (favoritesString != null && !favoritesString.isEmpty() && !favoritesString.equals("[]"))
                                ? new JSONArray(favoritesString)
                                : new JSONArray()
                        );

                        tlObj.put("hidden", rs.getBoolean("hidden"));
                        tlObj.put("cattype", rs.getInt("cattype"));
                        tlObj.put("ai", rs.getBoolean("ai"));

                        datasArray.put(tlObj);
                    }
                }

                objRoot.put("success", true);
                objRoot.put("type", "posts");
                objRoot.put("datas", datasArray);
            }

        } catch (Exception e) {
            e.printStackTrace();
            objRoot.put("success", false);
            objRoot.put("message", "Internal server error.");
        }

        response.getWriter().write(objRoot.toString());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}