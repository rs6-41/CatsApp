package get_profile;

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

import org.json.JSONObject;

/**
 * Servlet implementation class get_profile
 */
@WebServlet("/API/get_profile")
public class get_profile extends HttpServlet {
	private static final long serialVersionUID = 1L;
    /**
     * @see HttpServlet#HttpServlet()
     */
    public get_profile() {
        super();
        // TODO Auto-generated constructor stub
    }


	public static class userData {
		public String id;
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
		        + "?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Tokyo&characterEncoding=UTF-8";
		String USER = getServletContext().getInitParameter("DB_USER");
		String PASS = getServletContext().getInitParameter("DB_PASS");
		
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		
		String id = request.getParameter("id");
		JSONObject objRoot = new JSONObject();
		JSONObject objData = new JSONObject();
		
		if (id != null && !id.isEmpty()) {
		/*------------------------------------------*/
		/*DBからデータを取得する処理*/
		userData userData = new userData();
		
		Connection con = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASS);
			System.out.println("DB接続完了");
			
			String sql = "SELECT id, displayname, icon, verification, hidden, profile FROM `user` WHERE id = ?";
			PreparedStatement pstmt = con.prepareStatement(sql);
    		pstmt.setString(1, id);
    		ResultSet rs = pstmt.executeQuery();

    		if (rs.next()) {
				userData.id = rs.getString("id");
				userData.displayname = rs.getString("displayname");
				userData.icon = rs.getString("icon");
				userData.verification = rs.getBoolean("verification");
				userData.hidden = rs.getBoolean("hidden");
				userData.profile = rs.getString("profile");
				
				//成功
				objRoot.put("success", true);
				objRoot.put("type", "profile");
				
				//データ
				objData.put("id",userData.id);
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
			//失敗：idがない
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
