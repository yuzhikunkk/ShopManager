<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.shop.entity.StockOut, com.shop.entity.StockOutItem" %>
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
    List<StockOut> stockOutList = (List<StockOut>) request.getAttribute("stockOutList");
    if (stockOutList == null) {
        stockOutList = new ArrayList<StockOut>();
    }
    StockOut detail = (StockOut) request.getAttribute("detail");
    @SuppressWarnings("unchecked")
    List<StockOutItem> detailItems = (List<StockOutItem>) request.getAttribute("detailItems");
    if (detailItems == null) {
        detailItems = new ArrayList<StockOutItem>();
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
<title>出库单列表 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">
        出库单管理
        <small>销售出库 / 报损出库单据与明细</small>
    </div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <div class="form-actions" style="margin-bottom:16px;">
        <a class="btn btn-primary" href="${pageContext.request.contextPath}/stockOut?action=toAdd">+ 新建出库单</a>
        <a class="btn" href="${pageContext.request.contextPath}/stockOut?action=list">刷新列表</a>
    </div>

    <!-- 单据明细 -->
    <% if (detail != null) { %>
        <div class="detail-box">
            <div class="card-title">
                出库单明细
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/stockOut?action=list">收起</a>
            </div>
            <div class="detail-head">
                <span>单号：<b><%= esc(detail.getOutNo()) %></b></span>
                <span>类型：<b><%= esc(detail.getOutType()) %></b></span>
                <span>出库时间：<b><%= detail.getOutTime() == null ? "-" : sdf.format(detail.getOutTime()) %></b></span>
                <span>备注：<%= detail.getRemark() == null || detail.getRemark().isEmpty() ? "-" : esc(detail.getRemark()) %></span>
            </div>
            <% if (detailItems.isEmpty()) { %>
                <div class="empty">该单据没有明细记录。</div>
            <% } else { %>
                <table class="table">
                    <thead>
                        <tr>
                            <th>商品名称</th>
                            <th>规格</th>
                            <th class="num">数量</th>
                            <th class="num">单价（元）</th>
                            <th class="num">小计（元）</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (StockOutItem item : detailItems) { %>
                        <tr>
                            <td><b><%= esc(item.getGoodsName()) %></b></td>
                            <td class="muted"><%= item.getSpec() == null || item.getSpec().isEmpty() ? "-" : esc(item.getSpec()) %></td>
                            <td class="num"><%= item.getQuantity() %></td>
                            <td class="num"><%= item.getPrice() %></td>
                            <td class="num"><%= item.getAmount() %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <div class="total-line">出库合计：<b>￥<%= detail.getTotalAmount() %></b></div>
            <% } %>
        </div>
    <% } %>

    <!-- 出库单列表 -->
    <div class="card">
        <div class="card-title">出库单列表（共 <%= stockOutList.size() %> 张）</div>

        <% if (stockOutList.isEmpty()) { %>
            <div class="empty">暂无出库单，点击上方"新建出库单"开始销售或报损出库。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th>出库单号</th>
                        <th>出库类型</th>
                        <th>出库时间</th>
                        <th class="num">商品种数</th>
                        <th class="num">出库金额（元）</th>
                        <th>备注</th>
                        <th style="width:110px;">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (StockOut so : stockOutList) { %>
                    <tr>
                        <td><b><%= esc(so.getOutNo()) %></b></td>
                        <td>
                            <span class="badge <%= "销售出库".equals(so.getOutType()) ? "badge-sale" : "badge-loss" %>">
                                <%= esc(so.getOutType()) %>
                            </span>
                        </td>
                        <td class="muted"><%= so.getOutTime() == null ? "-" : sdf.format(so.getOutTime()) %></td>
                        <td class="num"><%= so.getItemCount() == null ? 0 : so.getItemCount() %></td>
                        <td class="num"><%= so.getTotalAmount() %></td>
                        <td class="muted"><%= so.getRemark() == null || so.getRemark().isEmpty() ? "-" : esc(so.getRemark()) %></td>
                        <td>
                            <a class="btn btn-sm btn-primary"
                               href="${pageContext.request.contextPath}/stockOut?action=detail&id=<%= so.getId() %>">查看明细</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>
<%@ include file="/WEB-INF/common/footer.jsp" %>
