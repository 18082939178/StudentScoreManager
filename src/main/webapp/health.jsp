<%@ page contentType="text/plain;charset=UTF-8" language="java" %>
<%@ page import="com.score.util.DBUtil" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.sql.ResultSet" %>
<%
    // 健康检查端点：不依赖登录，供部署后/巡检脚本探活
    // 返回格式：STATUS=OK|FAIL ; DB=UP|DOWN ; 时间戳
    response.setHeader("Cache-Control", "no-store");
    String status = "OK";
    String db = "DOWN";
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        stmt = conn.createStatement();
        rs = stmt.executeQuery("SELECT 1");
        if (rs.next()) {
            db = "UP";
        }
    } catch (Exception e) {
        status = "FAIL";
        db = "DOWN";
    } finally {
        DBUtil.close(conn, stmt, rs);
    }
    if (!"UP".equals(db)) {
        status = "FAIL";
        response.setStatus(503);
    }
    out.print("STATUS=" + status + ";DB=" + db + ";APP=StudentScoreManager;CONTAINER=Tomcat9;TIME="
            + new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()));
%>
