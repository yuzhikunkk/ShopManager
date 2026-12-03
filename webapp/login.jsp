<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("loginUser") != null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String msg = (String) request.getAttribute("msg");
    String paramMsg = request.getParameter("msg");
    if (msg == null) {
        if ("timeout".equals(paramMsg)) {
            msg = "登录状态已失效，请重新登录";
        } else if ("logout".equals(paramMsg)) {
            msg = "您已安全退出系统";
        }
    }
    String username = (String) request.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>登录 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body class="login-body">
    <div class="auth-card">

        <!-- 品牌介绍 -->
        <div class="auth-left">
            <span class="auth-badge">SHOP MANAGER</span>
            <h1>让每一笔收支<br>和每一件库存<br>都有据可查</h1>
            <p>面向小型店铺的一体化管理系统，把进货、销售、库存和财务流水放在同一处管理。</p>
            <ul class="auth-features">
                <li>采购入库自动增加库存并生成支出</li>
                <li>销售出库自动扣减库存并记录收入</li>
                <li>库存低于预警值自动标红提示</li>
                <li>按时间段统计利润与出入库台账</li>
            </ul>
        </div>

        <!-- 登录表单 -->
        <div class="auth-right">
            <h2>登录系统</h2>
            <div class="sub">请输入账号密码进入经营管理控制台</div>

            <% if (msg != null) { %>
                <div class="alert <%= ("您已安全退出系统".equals(msg)) ? "alert-success" : "alert-error" %>"><%= msg %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label>登录账号</label>
                    <input type="text" name="username" value="<%= username == null ? "" : username %>"
                           placeholder="请输入用户名" required autofocus>
                </div>
                <div class="form-group">
                    <label>登录密码</label>
                    <input type="password" name="password" placeholder="请输入密码" required>
                </div>
                <button type="submit" class="btn btn-primary">登 录</button>
            </form>

            <div class="auth-tip">默认账号 <b>admin</b> · 默认密码 <b>123456</b></div>
        </div>
    </div>
</body>
</html>
