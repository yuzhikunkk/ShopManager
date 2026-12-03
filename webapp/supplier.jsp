<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.shop.entity.Supplier" %>
<%!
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
    List<Supplier> supplierList = (List<Supplier>) request.getAttribute("supplierList");
    if (supplierList == null) {
        supplierList = new ArrayList<Supplier>();
    }
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) {
        keyword = "";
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
<title>供应商管理 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">供应商管理 <small>维护采购供货商信息</small></div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <!-- 新增 / 修改表单 -->
    <div class="card">
        <div class="card-title" id="formTitle">新增供应商</div>
        <form action="${pageContext.request.contextPath}/supplier" method="post" id="supplierForm">
            <input type="hidden" name="action" id="formAction" value="add">
            <input type="hidden" name="id" id="supplierId" value="">
            <div class="form-grid">
                <div class="form-group">
                    <label>供应商名称 <span class="warn-text">*</span></label>
                    <input type="text" name="name" id="supplierName" maxlength="100" required>
                </div>
                <div class="form-group">
                    <label>联系人</label>
                    <input type="text" name="contact" id="supplierContact" maxlength="50">
                </div>
                <div class="form-group">
                    <label>联系电话</label>
                    <input type="text" name="phone" id="supplierPhone" maxlength="30">
                </div>
                <div class="form-group">
                    <label>地址</label>
                    <input type="text" name="address" id="supplierAddress" maxlength="200">
                </div>
                <div class="form-group">
                    <label>备注</label>
                    <input type="text" name="remark" id="supplierRemark" maxlength="200">
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary" id="submitBtn">新增供应商</button>
                <button type="button" class="btn" onclick="resetForm()">重置</button>
            </div>
        </form>
    </div>

    <!-- 供应商列表 -->
    <div class="card">
        <div class="card-title">
            <span>供应商列表（共 <%= supplierList.size() %> 家）</span>
            <form class="inline-form" action="${pageContext.request.contextPath}/supplier" method="get" style="margin:0;">
                <input type="hidden" name="action" value="list">
                <input type="text" name="keyword" value="<%= esc(keyword) %>" placeholder="按供应商名称搜索" style="width:200px;">
                <button type="submit" class="btn btn-primary btn-sm">搜索</button>
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/supplier?action=list">全部</a>
            </form>
        </div>

        <% if (supplierList.isEmpty()) { %>
            <div class="empty">暂无供应商数据。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width:60px;">编号</th>
                        <th>供应商名称</th>
                        <th>联系人</th>
                        <th>联系电话</th>
                        <th>地址</th>
                        <th>备注</th>
                        <th style="width:150px;">创建时间</th>
                        <th style="width:140px;">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Supplier s : supplierList) { %>
                    <tr>
                        <td><%= s.getId() %></td>
                        <td><b><%= esc(s.getName()) %></b></td>
                        <td><%= s.getContact() == null ? "-" : esc(s.getContact()) %></td>
                        <td><%= s.getPhone() == null ? "-" : esc(s.getPhone()) %></td>
                        <td class="muted"><%= s.getAddress() == null || s.getAddress().isEmpty() ? "-" : esc(s.getAddress()) %></td>
                        <td class="muted"><%= s.getRemark() == null || s.getRemark().isEmpty() ? "-" : esc(s.getRemark()) %></td>
                        <td class="muted"><%= s.getCreateTime() == null ? "-" : sdf.format(s.getCreateTime()) %></td>
                        <td>
                            <button type="button" class="btn btn-sm"
                                    data-id="<%= s.getId() %>"
                                    data-name="<%= esc(s.getName()) %>"
                                    data-contact="<%= esc(s.getContact()) %>"
                                    data-phone="<%= esc(s.getPhone()) %>"
                                    data-address="<%= esc(s.getAddress()) %>"
                                    data-remark="<%= esc(s.getRemark()) %>"
                                    onclick="editSupplier(this)">编辑</button>
                            <a class="btn btn-sm btn-danger"
                               href="${pageContext.request.contextPath}/supplier?action=delete&id=<%= s.getId() %>"
                               onclick="return confirm('确定删除供应商【<%= esc(s.getName()) %>】吗？');">删除</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>

<script>
function editSupplier(btn) {
    document.getElementById('formAction').value = 'update';
    document.getElementById('supplierId').value = btn.dataset.id;
    document.getElementById('supplierName').value = btn.dataset.name || '';
    document.getElementById('supplierContact').value = btn.dataset.contact || '';
    document.getElementById('supplierPhone').value = btn.dataset.phone || '';
    document.getElementById('supplierAddress').value = btn.dataset.address || '';
    document.getElementById('supplierRemark').value = btn.dataset.remark || '';
    document.getElementById('formTitle').textContent = '编辑供应商（编号 ' + btn.dataset.id + '）';
    document.getElementById('submitBtn').textContent = '保存修改';
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function resetForm() {
    document.getElementById('formAction').value = 'add';
    document.getElementById('supplierId').value = '';
    document.getElementById('supplierName').value = '';
    document.getElementById('supplierContact').value = '';
    document.getElementById('supplierPhone').value = '';
    document.getElementById('supplierAddress').value = '';
    document.getElementById('supplierRemark').value = '';
    document.getElementById('formTitle').textContent = '新增供应商';
    document.getElementById('submitBtn').textContent = '新增供应商';
}
</script>
<%@ include file="/WEB-INF/common/footer.jsp" %>
