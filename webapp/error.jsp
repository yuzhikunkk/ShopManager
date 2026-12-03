<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>系统提示 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<div class="container" style="max-width:720px;margin-top:80px;">
    <div class="card" style="text-align:center;padding:46px 30px;">
        <h2 style="color:#b3261e;margin-bottom:12px;">系统提示</h2>
        <p style="color:#5a6b82;margin-bottom:22px;">
            <%
                String detail = null;
                if (exception != null && exception.getMessage() != null) {
                    detail = exception.getMessage();
                } else {
                    Object statusCode = request.getAttribute("javax.servlet.error.status_code");
                    detail = statusCode == null ? "页面不存在或系统繁忙，请稍后重试。" : "请求的资源不存在（HTTP " + statusCode + "）。";
                }
            %>
            <%= detail %>
        </p>
        <a class="btn btn-primary" href="${pageContext.request.contextPath}/index.jsp">返回首页</a>
    </div>
</div>
</body>
</html>
