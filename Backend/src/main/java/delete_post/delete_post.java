package delete_post;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONObject;


/**
 * Servlet implementation class User
 */
@WebServlet("/API/delete_post")
public class delete_post extends HttpServlet {
	private static final long serialVersionUID = 1L;
    /**
     * @see HttpServlet#HttpServlet()
     */
    public delete_post() {
        super();
        // TODO Auto-generated constructor stub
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
		
		String delkey = request.getParameter("delkey");
		JSONObject objRoot = new JSONObject();
		
		/*------------------------------------------*/
		/*DBからデータを取得する処理*/
		
		Connection con = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			con = DriverManager.getConnection(URL, USER, PASS);
			System.out.println("DB接続完了");
			
			String sql = "";
			if (delkey != null && !delkey.isEmpty()) {
			    sql = "DELETE FROM post WHERE delkey = ?;";
			    try (PreparedStatement pstmt = con.prepareStatement(sql)) {
			        pstmt.setString(1, delkey);
			        int deleted = pstmt.executeUpdate();
			        if (deleted > 0) {
			            objRoot.put("success", true);
			            objRoot.put("message", "削除成功");
			        } else {
			            objRoot.put("success", false);
			            objRoot.put("message", "Post does not exist.");
			        }
			    }
			} else {
				objRoot.put("success", false);
	    		objRoot.put("message", "delkey is request.");
			}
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
