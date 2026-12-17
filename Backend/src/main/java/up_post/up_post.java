package up_post;

import java.io.BufferedReader;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;

@WebServlet("/API/up_post")
public class up_post extends HttpServlet {
	private static final long serialVersionUID = 1L;
    public up_post() {
        super();
    }
    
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
        public String delkey;
	}
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		String DATABASE_NAME = getServletContext().getInitParameter("DB_NAME");
		String URL = getServletContext().getInitParameter("DB_URL")
			    + DATABASE_NAME
			    + "?characterEncoding=UTF-8"
			    + "&useSSL=false"
			    + "&serverTimezone=Asia/Tokyo";
		String USER = getServletContext().getInitParameter("DB_USER");
		String PASS = getServletContext().getInitParameter("DB_PASS");
		
		request.setCharacterEncoding("UTF-8");
		 StringBuilder sb = new StringBuilder();
	        BufferedReader reader = request.getReader();
	        String line;
	        while ((line = reader.readLine()) != null) {
	            sb.append(line);
	        }
	        String jsonString = sb.toString();

	        // org.jsonでパース
	        JSONObject jsonObject = new JSONObject(jsonString);
	        
	        //データを取得
	        TLData tlData = new TLData();
	        tlData.id = jsonObject.optString("id");
	        tlData.postID = jsonObject.optString("postID");
	        tlData.title = jsonObject.optString("title");
	        tlData.description = jsonObject.optString("description");
	        tlData.imageURL = jsonObject.optJSONArray("imageURL");
	        tlData.date = jsonObject.optString("date");
	        tlData.favorite = jsonObject.optJSONArray("favorite");
	        tlData.hidden = jsonObject.optBoolean("hidden");
	        tlData.cattype = jsonObject.optInt("cattype");
	        tlData.ai = jsonObject.optBoolean("ai");
	        tlData.delkey = jsonObject.optString("delkey");
	        
	        //格納
			JSONObject objRoot = new JSONObject();
			Connection con = null;
			try {
				Class.forName("com.mysql.cj.jdbc.Driver");
				con = DriverManager.getConnection(URL, USER, PASS);
				System.out.println("DB接続完了");
				
				String sql = "";
				PreparedStatement pstmt = null;
				sql = "INSERT INTO post (`id`,`postID`,`title`,`description`,`imageURL`,`date`,`favorite`,`hidden`,`cattype`,`ai`,`delkey`) VALUES(?,?,?,?,?,?,?,?,?,?,?);";
				pstmt = con.prepareStatement(sql);
				try (PreparedStatement ps = con.prepareStatement(sql)) {
			        ps.setString(1, tlData.id);
			        ps.setString(2, tlData.postID);
			        ps.setString(3, tlData.title);
			        ps.setString(4, tlData.description);
			        ps.setString(5, tlData.imageURL != null ? tlData.imageURL.toString() : "[]");
			        String dateStr = tlData.date;
			        Timestamp timestamp;
			        if (dateStr != null && !dateStr.isEmpty()) {
			            dateStr = dateStr.replace("T", " ").split("\\.")[0];
			            timestamp = Timestamp.valueOf(dateStr);
			        } else {
			            timestamp = new Timestamp(System.currentTimeMillis());
			        }
			        ps.setTimestamp(6, timestamp);
			        ps.setString(7, "[]");
			        ps.setBoolean(8, tlData.hidden != null ? tlData.hidden : false);
			        ps.setInt(9, tlData.cattype);
			        ps.setBoolean(10, tlData.ai != null ? tlData.ai : false);
			        ps.setString(11, tlData.delkey);
			        ps.executeUpdate();
			    }
				
				//成功
				objRoot.put("success", true);
				objRoot.put("message", "");
				objRoot.put("error", "");
	    		
	    		pstmt.close();
	    		con.close();
			} catch (ClassNotFoundException | SQLException e) {
				e.printStackTrace();
				objRoot.put("success", false);
	    		objRoot.put("message", "Internal server error.");
			} finally {
				try {
					if(null != con) {
						con.close();
					}
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
			response.setContentType("application/json");
			response.setCharacterEncoding("UTF-8");
			response.getWriter().write(objRoot.toString());
	}

}
