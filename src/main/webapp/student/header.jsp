<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String _uri = request.getRequestURI();
    String _ctx = request.getContextPath();
    String _home = "", _score = "";
    if (_uri.contains("/student/index.jsp")) _home = "active";
    else if (_uri.contains("/student/myScore")) _score = "active";
%>
<nav class="navbar">
    <div class="brand">🎓 成绩管理系统</div>
    <div class="menu">
        <a href="<%=_ctx%>/student/index.jsp" class="<%=_home%>">首页</a>
        <a href="<%=_ctx%>/student/myScore" class="<%=_score%>">我的成绩</a>
    </div>
    <div class="user-info">
        <span>🧑‍🎓 <c:out value="${loginUser.name}"/>（学生）</span>
        <a href="<%=_ctx%>/changePwd">修改密码</a>
        <a href="<%=_ctx%>/logout">退出登录</a>
    </div>
</nav>
