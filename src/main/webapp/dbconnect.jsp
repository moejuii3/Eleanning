<%-- dbconnect.jsp : ใช้ include ในหน้าอื่น เพื่อขอ Connection --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%!
    // Helper: คืน Connection จาก MySQL
    public Connection getConn() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/elearning_1189"
                   + "?useSSL=false&serverTimezone=Asia/Bangkok"
                   + "&characterEncoding=UTF-8&allowPublicKeyRetrieval=true";
        return DriverManager.getConnection(url, "root", "");
    }
%>
