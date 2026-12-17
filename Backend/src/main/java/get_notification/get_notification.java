package get_notification;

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
@WebServlet("/API/get_notification")
public class get_notification extends HttpServlet {
	private static final long serialVersionUID = 1L;
    /**
     * @see HttpServlet#HttpServlet()
     */
    public get_notification() {
        super();
        // TODO Auto-generated constructor stub
    }


	public static class notificationData {
		public String uid;
		public String type;
		public String postid;
		public String sender;
		public Boolean readed;
	}
	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		String DATABASE_NAME = getServletContext().getInitParameter("DB_NAME");
		String URL = getServletContext().getInitParameter("DB_URL")
			    + DATABASE_NAME
			    + "?allowPublicKeyRetrieval=true&characterEncoding=UTF-8"
			    + "&useSSL=false"
			    + "&serverTimezone=Asia/Tokyo";
		String USER = getServletContext().getInitParameter("DB_USER");
		String PASS = getServletContext().getInitParameter("DB_PASS");
		
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		
		String id = request.getParameter("id");
		JSONObject objRoot = new JSONObject();
		
		if (id != null && !id.isEmpty()) {
		/*------------------------------------------*/
		/*DBからデータを取得する処理*/
		notificationData notificationData = new notificationData();
		
		Connection con = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASS);
			System.out.println("DB接続完了");
			
			String sql = "SELECT uid, type, postid, sender, readed FROM notification WHERE id = ? ORDER BY uid DESC";
			PreparedStatement pstmt = con.prepareStatement(sql);
    		pstmt.setString(1, id);
    		ResultSet rs = pstmt.executeQuery();
    		JSONArray datasArray = new JSONArray();

    		while (rs.next()) {
    		    JSONObject dataObj = new JSONObject();
    		    dataObj.put("id", rs.getString("uid"));
    		    dataObj.put("type", rs.getString("type"));
    		    dataObj.put("postid", rs.getString("postid"));
    		    dataObj.put("sender", rs.getString("sender"));
    		    dataObj.put("readed", rs.getBoolean("readed"));

    		    datasArray.put(dataObj);
    		}

    		if (datasArray.length() > 0) {
    		    objRoot.put("success", true);
    		    objRoot.put("type", "notifications");
    		    objRoot.put("datas", datasArray);
        		
                //既読
    			sql = "UPDATE notification SET readed=1 WHERE id=? AND uid<=?";
    			try (PreparedStatement ps = con.prepareStatement(sql)) {
    		        ps.setString(1, id);
                    ps.setInt(2, datasArray.getJSONObject(0).getInt("id"));
    		        ps.executeUpdate();
    		    }
    		} else {
    		    objRoot.put("success", false);
    		    objRoot.put("message", "id is not found.");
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
			objRoot.put("message", "id is required.");
			System.out.println("エラー：idが指定されていません");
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
