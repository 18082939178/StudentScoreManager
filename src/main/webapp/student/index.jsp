<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>学生首页 - 班级学生成绩管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<%@ include file="header.jsp" %>
<div class="container">
    <div class="welcome-banner">
        <h2>欢迎，<c:out value="${loginUser.name}"/> 同学</h2>
        <p>班级学生成绩管理系统 —— 学生查询中心</p>
    </div>

    <div class="func-grid">
        <a class="func-card" href="${pageContext.request.contextPath}/student/myScore">
            <div class="icon">📖</div>
            <h3>我的成绩</h3>
            <p>查看本人各科成绩与个人统计</p>
        </a>
    </div>
</div>
</body>
</html>
