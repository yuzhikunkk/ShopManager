<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.shop.entity.GoodsCategory" %>
<%!
    /** HTML 转义，避免特殊字符破坏页面结构 */
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
%>
<%
    @SuppressWarnings("unchecked")
    List<GoodsCategory> categoryList = (List<GoodsCategory>) request.getAttribute("categoryList");
    if (categoryList == null) {
        categoryList = new ArrayList<GoodsCategory>();
    }
    String msg = (String) session.getAttribute("msg");
    if (msg != null) {
        session.removeAttribute("msg");
    }
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>商品分类管理 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">商品分类管理 <small>维护商品所属分类</small></div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <!-- 新增 / 修改表单 -->
    <div class="card">
        <div class="card-title" id="formTitle">新增分类</div>
        <form action="${pageContext.request.contextPath}/category" method="post" id="categoryForm">
            <input type="hidden" name="action" id="formAction" value="add">
            <input type="hidden" name="id" id="categoryId" value="">
            <div class="form-grid">
                <div class="form-group">
                    <label>分类名称 <span class="warn-text">*</span></label>
                    <input type="text" name="name" id="categoryName" maxlength="50" required>
                </div>
                <div class="form-group">
                    <label>备注</label>
                    <input type="text" name="remark" id="categoryRemark" maxlength="200">
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary" id="submitBtn">新增分类</button>
                <button type="button" class="btn" onclick="resetForm()">重置</button>
            </div>
        </form>
    </div>

    <!-- 分类列表 -->
    <div class="card">
        <div class="card-title">
            <span>分类列表（共 <%= categoryList.size() %> 个）</span>
        </div>
        <% if (categoryList.isEmpty()) { %>
            <div class="empty">暂无分类数据，请先新增商品分类。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width:70px;">编号</th>
                        <th>分类名称</th>
                        <th>备注</th>
                        <th class="num" style="width:110px;">商品数量</th>
                        <th style="width:150px;">创建时间</th>
                        <th style="width:140px;">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (GoodsCategory c : categoryList) { %>
                    <tr>
                        <td><%= c.getId() %></td>
                        <td><b><%= esc(c.getName()) %></b></td>
                        <td class="muted"><%= c.getRemark() == null || c.getRemark().isEmpty() ? "-" : esc(c.getRemark()) %></td>
                        <td class="num"><%= c.getGoodsCount() == null ? 0 : c.getGoodsCount() %></td>
                        <td class="muted"><%= c.getCreateTime() == null ? "-" : sdf.format(c.getCreateTime()) %></td>
                        <td>
                            <button type="button" class="btn btn-sm"
                                    data-id="<%= c.getId() %>"
                                    data-name="<%= esc(c.getName()) %>"
                                    data-remark="<%= esc(c.getRemark()) %>"
                                    onclick="editCategory(this)">编辑</button>
                            <a class="btn btn-sm btn-danger"
                               href="${pageContext.request.contextPath}/category?action=delete&id=<%= c.getId() %>"
                               onclick="return confirm('确定删除分类【<%= esc(c.getName()) %>】吗？');">删除</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>

<script>
function editCategory(btn) {
    document.getElementById('formAction').value = 'update';
    document.getElementById('categoryId').value = btn.dataset.id;
    document.getElementById('categoryName').value = btn.dataset.name || '';
    document.getElementById('categoryRemark').value = btn.dataset.remark || '';
    document.getElementById('formTitle').textContent = '编辑分类（编号 ' + btn.dataset.id + '）';
    document.getElementById('submitBtn').textContent = '保存修改';
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function resetForm() {
    document.getElementById('formAction').value = 'add';
    document.getElementById('categoryId').value = '';
    document.getElementById('categoryName').value = '';
    document.getElementById('categoryRemark').value = '';
    document.getElementById('formTitle').textContent = '新增分类';
    document.getElementById('submitBtn').textContent = '新增分类';
}
</script>
<%@ include file="/WEB-INF/common/footer.jsp" %>
