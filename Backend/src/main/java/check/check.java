package check;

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
 * Servlet implementation class check
 */
@WebServlet("/API")
public class check extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public check() {
        super();
        // TODO Auto-generated constructor stub
    }

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// TODO Auto-generated method stub
		String DATABASE_NAME = getServletContext().getInitParameter("DB_NAME");
		String URL = getServletContext().getInitParameter("DB_URL")
		        + DATABASE_NAME
		        + "?allowPublicKeyRetrieval=true&useSSL=false&serverTimezone=Asia/Tokyo&characterEncoding=UTF-8";
		String USER = getServletContext().getInitParameter("DB_USER");
		String PASS = getServletContext().getInitParameter("DB_PASS");
		
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		Connection con = null;
		JSONObject objRoot = new JSONObject();
		JSONObject objMes = new JSONObject();
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASS);
			System.out.println("DB接続完了");
			
			String sql = "";
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			sql = "SELECT `status`, `uuid`, `message_ja`, `message_en`, `message_cs`, `message_ct` FROM `status`;";
pstmt = con.prepareStatement(sql);
	    	rs = pstmt.executeQuery();

    		if (rs.next()) {
    			objRoot.put("status", rs.getBoolean("status"));
    			objMes.put("uuid", rs.getString("uuid"));
    			objMes.put("ja", rs.getString("message_ja"));
    			objMes.put("en", rs.getString("message_en"));
    			objMes.put("cs", rs.getString("message_cs"));
    			objMes.put("ct", rs.getString("message_ct"));
    		} else {
    			objRoot.put("status", false);
    			objMes.put("uuid", "");
    			objMes.put("ja", "サーバー停止中");
    			objMes.put("en", "Server stopped");
    			objMes.put("cs", "已停服");
    			objMes.put("ct", "已停服");
    		}
		} catch (ClassNotFoundException | SQLException e) {
			e.printStackTrace();
			objRoot.put("status", false);
			objMes.put("uuid", "");
			objMes.put("ja", "サーバー停止中");
			objMes.put("en", "Server stopped");
			objMes.put("cs", "已停服");
			objMes.put("ct", "已停服");
		} finally {
			try {
				if(null != con) {
					con.close();
				}
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		objRoot.put("message",objMes);
		response.getWriter().write(objRoot.toString());
	}

}
