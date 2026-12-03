<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.net.URLEncoder, com.shop.entity.Goods, com.shop.entity.GoodsCategory" %>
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
    List<Goods> goodsList = (List<Goods>) request.getAttribute("goodsList");
    if (goodsList == null) {
        goodsList = new ArrayList<Goods>();
    }
    @SuppressWarnings("unchecked")
    List<GoodsCategory> categoryList = (List<GoodsCategory>) request.getAttribute("categoryList");
    if (categoryList == null) {
        categoryList = new ArrayList<GoodsCategory>();
    }
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) {
        keyword = "";
    }
    Integer categoryId = (Integer) request.getAttribute("categoryId");
    Integer pageNo = (Integer) request.getAttribute("page");
    if (pageNo == null) {
        pageNo = 1;
    }
    Integer totalPage = (Integer) request.getAttribute("totalPage");
    if (totalPage == null) {
        totalPage = 1;
    }
    Integer total = (Integer) request.getAttribute("total");
    if (total == null) {
        total = 0;
    }
    String msg = (String) session.getAttribute("msg");
    if (msg != null) {
        session.removeAttribute("msg");
    }

    StringBuilder baseParams = new StringBuilder("action=list");
    if (!keyword.isEmpty()) {
        baseParams.append("&keyword=").append(URLEncoder.encode(keyword, "UTF-8"));
    }
    if (categoryId != null) {
        baseParams.append("&categoryId=").append(categoryId);
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>商品档案管理 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">商品档案管理 <small>商品信息维护 · 实时库存 · 库存预警</small></div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <!-- 新增 / 修改表单 -->
    <div class="card">
        <div class="card-title" id="formTitle">新增商品</div>
        <form action="${pageContext.request.contextPath}/goods" method="post" id="goodsForm">
            <input type="hidden" name="action" id="formAction" value="add">
            <input type="hidden" name="id" id="goodsId" value="">
            <div class="form-grid">
                <div class="form-group">
                    <label>商品名称 <span class="warn-text">*</span></label>
                    <input type="text" name="name" id="goodsName" maxlength="100" required>
                </div>
                <div class="form-group">
                    <label>所属分类</label>
                    <select name="categoryId" id="goodsCategory">
                        <option value="0">-- 未分类 --</option>
                        <% for (GoodsCategory c : categoryList) { %>
                            <option value="<%= c.getId() %>"><%= esc(c.getName()) %></option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label>规格</label>
                    <input type="text" name="spec" id="goodsSpec" maxlength="100" placeholder="如：500ml/瓶">
                </div>
                <div class="form-group">
                    <label>进价（元）</label>
                    <input type="number" name="purchasePrice" id="goodsPurchasePrice" step="0.01" min="0" value="0">
                </div>
                <div class="form-group">
                    <label>售价（元）</label>
                    <input type="number" name="salePrice" id="goodsSalePrice" step="0.01" min="0" value="0">
                </div>
                <div class="form-group">
                    <label>当前库存</label>
                    <input type="number" name="stock" id="goodsStock" min="0" value="0">
                </div>
                <div class="form-group">
                    <label>库存预警值</label>
                    <input type="number" name="warnStock" id="goodsWarnStock" min="0" value="0">
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary" id="submitBtn">新增商品</button>
                <button type="button" class="btn" onclick="resetForm()">重置</button>
            </div>
        </form>
    </div>

    <!-- 查询条件 -->
    <div class="card">
        <form class="inline-form" action="${pageContext.request.contextPath}/goods" method="get">
            <input type="hidden" name="action" value="list">
            <div class="form-group">
                <label>商品名称</label>
                <input type="text" name="keyword" value="<%= esc(keyword) %>" placeholder="输入名称模糊查询">
            </div>
            <div class="form-group">
                <label>所属分类</label>
                <select name="categoryId">
                    <option value="">全部分类</option>
                    <% for (GoodsCategory c : categoryList) { %>
                        <option value="<%= c.getId() %>" <%= (categoryId != null && categoryId.equals(c.getId())) ? "selected" : "" %>>
                            <%= esc(c.getName()) %>
                        </option>
                    <% } %>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">查询</button>
            <a class="btn" href="${pageContext.request.contextPath}/goods?action=list">重置</a>
        </form>
    </div>

    <!-- 商品列表 -->
    <div class="card">
        <div class="card-title">
            <span>商品列表（共 <%= total %> 条，当前第 <%= pageNo %> / <%= totalPage %> 页）</span>
            <span class="muted" style="font-size:12.5px;font-weight:400;">库存 ≤ 预警值的商品以红色标记</span>
        </div>

        <% if (goodsList.isEmpty()) { %>
            <div class="empty">没有查询到符合条件的商品。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width:60px;">编号</th>
                        <th>商品名称</th>
                        <th>分类</th>
                        <th>规格</th>
                        <th class="num">进价</th>
                        <th class="num">售价</th>
                        <th class="num">库存</th>
                        <th class="num">预警值</th>
                        <th>状态</th>
                        <th style="width:130px;">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Goods g : goodsList) { %>
                    <tr class="<%= g.isWarning() ? "warn-row" : "" %>">
                        <td><%= g.getId() %></td>
                        <td><b><%= esc(g.getName()) %></b></td>
                        <td><%= g.getCategoryName() == null ? "未分类" : esc(g.getCategoryName()) %></td>
                        <td class="muted"><%= g.getSpec() == null || g.getSpec().isEmpty() ? "-" : esc(g.getSpec()) %></td>
                        <td class="num"><%= g.getPurchasePrice() %></td>
                        <td class="num"><%= g.getSalePrice() %></td>
                        <td class="num"><b><%= g.getStock() %></b></td>
                        <td class="num"><%= g.getWarnStock() %></td>
                        <td>
                            <% if (g.isWarning()) { %>
                                <span class="warn-text">库存不足</span>
                            <% } else { %>
                                <span class="badge">正常</span>
                            <% } %>
                        </td>
                        <td>
                            <button type="button" class="btn btn-sm"
                                    data-id="<%= g.getId() %>"
                                    data-name="<%= esc(g.getName()) %>"
                                    data-category="<%= g.getCategoryId() == null ? 0 : g.getCategoryId() %>"
                                    data-spec="<%= esc(g.getSpec()) %>"
                                    data-purchase="<%= g.getPurchasePrice() %>"
                                    data-sale="<%= g.getSalePrice() %>"
                                    data-stock="<%= g.getStock() %>"
                                    data-warn="<%= g.getWarnStock() %>"
                                    onclick="editGoods(this)">编辑</button>
                            <a class="btn btn-sm btn-danger"
                               href="${pageContext.request.contextPath}/goods?action=delete&id=<%= g.getId() %>"
                               onclick="return confirm('确定删除商品【<%= esc(g.getName()) %>】吗？');">删除</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>

            <!-- 分页 -->
            <div class="pagination">
                <% if (pageNo > 1) { %>
                    <a href="${pageContext.request.contextPath}/goods?<%= baseParams %>&page=<%= pageNo - 1 %>">上一页</a>
                <% } else { %>
                    <span class="disabled">上一页</span>
                <% } %>

                <% for (int i = 1; i <= totalPage; i++) { %>
                    <% if (i == pageNo) { %>
                        <span class="current"><%= i %></span>
                    <% } else { %>
                        <a href="${pageContext.request.contextPath}/goods?<%= baseParams %>&page=<%= i %>"><%= i %></a>
                    <% } %>
                <% } %>

                <% if (pageNo < totalPage) { %>
                    <a href="${pageContext.request.contextPath}/goods?<%= baseParams %>&page=<%= pageNo + 1 %>">下一页</a>
                <% } else { %>
                    <span class="disabled">下一页</span>
                <% } %>
            </div>
        <% } %>
    </div>
</div>

<script>
function editGoods(btn) {
    var d = btn.dataset;
    document.getElementById('formAction').value = 'update';
    document.getElementById('goodsId').value = d.id;
    document.getElementById('goodsName').value = d.name || '';
    document.getElementById('goodsCategory').value = d.category || '0';
    document.getElementById('goodsSpec').value = d.spec || '';
    document.getElementById('goodsPurchasePrice').value = d.purchase || '0';
    document.getElementById('goodsSalePrice').value = d.sale || '0';
    document.getElementById('goodsStock').value = d.stock || '0';
    document.getElementById('goodsWarnStock').value = d.warn || '0';
    document.getElementById('formTitle').textContent = '编辑商品（编号 ' + d.id + '）';
    document.getElementById('submitBtn').textContent = '保存修改';
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function resetForm() {
    document.getElementById('formAction').value = 'add';
    document.getElementById('goodsId').value = '';
    document.getElementById('goodsForm').reset();
    document.getElementById('formTitle').textContent = '新增商品';
    document.getElementById('submitBtn').textContent = '新增商品';
}
</script>
<%@ include file="/WEB-INF/common/footer.jsp" %>
