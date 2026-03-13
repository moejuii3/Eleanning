<%-- common/db.jsp : JDBC connection helper - include at top of every page --%>
<%@ page import="java.sql.*" %>
<%!
    static final String DB_URL  = "jdbc:mysql://localhost:3306/elearning_1189?useSSL=false&serverTimezone=Asia/Bangkok&characterEncoding=UTF-8&allowPublicKeyRetrieval=true";
    static final String DB_USER = "root";
    static final String DB_PASS = "";

    static {
        try { Class.forName("com.mysql.cj.jdbc.Driver"); }
        catch (ClassNotFoundException e) { e.printStackTrace(); }
    }

    Connection getConn() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    /* ── Session helpers ── */
    boolean isLoggedIn(javax.servlet.http.HttpSession s) {
        return s.getAttribute("userId") != null;
    }
    String getRole(javax.servlet.http.HttpSession s) {
        Object r = s.getAttribute("role");
        return r == null ? "" : r.toString();
    }

    /* ── XSS guard ── */
    String esc(Object o) {
        if (o == null) return "";
        return o.toString()
                .replace("&","&amp;").replace("<","&lt;")
                .replace(">","&gt;").replace("\"","&quot;");
    }

    /* ── Convert YouTube URL → embed URL ── */
    String toEmbed(String url) {
        if (url == null) return "";
        url = url.trim();
        // already embed
        if (url.contains("/embed/")) return url;
        // youtu.be short
        if (url.contains("youtu.be/")) {
            String id = url.substring(url.lastIndexOf("youtu.be/") + 9);
            if (id.contains("?")) id = id.substring(0, id.indexOf("?"));
            return "https://www.youtube.com/embed/" + id;
        }
        // youtube.com/watch?v=
        if (url.contains("youtube.com/watch")) {
            java.util.regex.Matcher m = java.util.regex.Pattern
                .compile("[?&]v=([^&]+)").matcher(url);
            if (m.find()) return "https://www.youtube.com/embed/" + m.group(1);
        }
        return url;
    }
%>
