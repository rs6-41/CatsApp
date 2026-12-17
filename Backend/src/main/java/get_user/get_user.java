package get_user;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.json.JSONObject;


/**
 * Servlet implementation class User
 */
@WebServlet("/API/get_user")
public class get_user extends HttpServlet {
	private static final long serialVersionUID = 1L;
    /**
     * @see HttpServlet#HttpServlet()
     */
    public get_user() {
        super();
        // TODO Auto-generated constructor stub
    }


	public static class userData {
		public String ssohash;
		public String id;
		public JSONArray deviceToken;
		public String icon;
		public String displayname;
		public Boolean verification;
		public Boolean hidden;
		public String profile;
	}
	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		String DATABASE_NAME = getServletContext().getInitParameter("DB_NAME");
		String URL = getServletContext().getInitParameter("DB_URL")
			    + DATABASE_NAME
			    + "?characterEncoding=UTF-8"
			    + "&useSSL=false"
			    + "&serverTimezone=Asia/Tokyo";
		String USER = getServletContext().getInitParameter("DB_USER");
		String PASS = getServletContext().getInitParameter("DB_PASS");
		
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		
		String ssohash = request.getParameter("ssohash");
		JSONObject objRoot = new JSONObject();
		JSONObject objData = new JSONObject();
		
		if (ssohash != null && !ssohash.isEmpty()) {
		/*------------------------------------------*/
		/*DBからデータを取得する処理*/
		userData userData = new userData();
		
		Connection con = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASS);
			System.out.println("DB接続完了");
			
			String sql = "SELECT ssohash, id, deviceToken, displayname, icon, verification, hidden, profile FROM `user` WHERE ssohash = ?";
			PreparedStatement pstmt = con.prepareStatement(sql);
    		pstmt.setString(1, ssohash);
    		ResultSet rs = pstmt.executeQuery();

    		if (rs.next()) {
				userData.ssohash = rs.getString("ssohash");
				userData.id = rs.getString("id");
				String deviceTokenString = rs.getString("deviceToken");
				if (deviceTokenString == null ||
				    deviceTokenString.trim().isEmpty() ||
				    deviceTokenString.equals("[]")) {

				    userData.deviceToken = null;

				} else {
				    try {
				        userData.deviceToken = new JSONArray(deviceTokenString);
				    } catch (Exception e) {
				        userData.deviceToken = null;
				    }
				}
				userData.displayname = rs.getString("displayname");
				userData.icon = rs.getString("icon");
				userData.verification = rs.getBoolean("verification");
				userData.hidden = rs.getBoolean("hidden");
				userData.profile = rs.getString("profile");
				
				//成功
				objRoot.put("success", true);
				objRoot.put("type", "userData");
				
				//データ
				objData.put("ssohash",userData.ssohash);
				objData.put("id",userData.id);
				if (userData.deviceToken == null) {
				    objData.put("deviceToken", JSONObject.NULL);
				} else {
				    objData.put("deviceToken", userData.deviceToken);
				}
				objData.put("displayname",userData.displayname);
				objData.put("icon",userData.icon);
				objData.put("verification",userData.verification);
				objData.put("hidden",userData.hidden);
				objData.put("profile",userData.profile);
				objRoot.put("data", objData);
				
    			System.out.print("ユーザーデータ取得成功");
    		} else {
    			//失敗：ユーザーが見つからない
    			objRoot.put("success", false);
    			objRoot.put("message", "ssohash is not found.");
    			System.out.println("エラー：ユーザーが見つかりません");
    		}
    		rs.close();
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
		/*------------------------------------------*/
		
		} else {
			//失敗：ssohashがない
			objRoot.put("success", false);
			objRoot.put("message", "ssohash is required.");
			System.out.println("エラー：ssohashが指定されていません");
		}
		
		response.getWriter().write(objRoot.toString());
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// TODO Auto-generated method stub
		doGet(request, response);
	}

}
