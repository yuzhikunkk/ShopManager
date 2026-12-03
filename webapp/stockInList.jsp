<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.shop.entity.StockIn, com.shop.entity.StockInItem" %>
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
    List<StockIn> stockInList = (List<StockIn>) request.getAttribute("stockInList");
    if (stockInList == null) {
        stockInList = new ArrayList<StockIn>();
    }
    StockIn detail = (StockIn) request.getAttribute("detail");
    @SuppressWarnings("unchecked")
    List<StockInItem> detailItems = (List<StockInItem>) request.getAttribute("detailItems");
    if (detailItems == null) {
        detailItems = new ArrayList<StockInItem>();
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
<title>入库单列表 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">
        入库单管理
        <small>采购入库单列表与单据明细</small>
    </div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <div class="form-actions" style="margin-bottom:16px;">
        <a class="btn btn-primary" href="${pageContext.request.contextPath}/stockIn?action=toAdd">+ 新建入库单</a>
        <a class="btn" href="${pageContext.request.contextPath}/stockIn?action=list">刷新列表</a>
    </div>

    <!-- 单据明细 -->
    <% if (detail != null) { %>
        <div class="detail-box">
            <div class="card-title">
                入库单明细
                <a class="btn btn-sm" href="${pageContext.request.contextPath}/stockIn?action=list">收起</a>
            </div>
            <div class="detail-head">
                <span>单号：<b><%= esc(detail.getInNo()) %></b></span>
                <span>供应商：<b><%= detail.getSupplierName() == null ? "-" : esc(detail.getSupplierName()) %></b></span>
                <span>入库时间：<b><%= detail.getInTime() == null ? "-" : sdf.format(detail.getInTime()) %></b></span>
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
                    <% for (StockInItem item : detailItems) { %>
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
                <div class="total-line">入库合计：<b>￥<%= detail.getTotalAmount() %></b></div>
            <% } %>
        </div>
    <% } %>

    <!-- 入库单列表 -->
    <div class="card">
        <div class="card-title">入库单列表（共 <%= stockInList.size() %> 张）</div>

        <% if (stockInList.isEmpty()) { %>
            <div class="empty">暂无入库单，点击上方"新建入库单"开始采购入库。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th>入库单号</th>
                        <th>供应商</th>
                        <th>入库时间</th>
                        <th class="num">商品种数</th>
                        <th class="num">入库金额（元）</th>
                        <th>备注</th>
                        <th style="width:110px;">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (StockIn si : stockInList) { %>
                    <tr>
                        <td><b><%= esc(si.getInNo()) %></b></td>
                        <td><%= si.getSupplierName() == null ? "-" : esc(si.getSupplierName()) %></td>
                        <td class="muted"><%= si.getInTime() == null ? "-" : sdf.format(si.getInTime()) %></td>
                        <td class="num"><%= si.getItemCount() == null ? 0 : si.getItemCount() %></td>
                        <td class="num"><%= si.getTotalAmount() %></td>
                        <td class="muted"><%= si.getRemark() == null || si.getRemark().isEmpty() ? "-" : esc(si.getRemark()) %></td>
                        <td>
                            <a class="btn btn-sm btn-primary"
                               href="${pageContext.request.contextPath}/stockIn?action=detail&id=<%= si.getId() %>">查看明细</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>
<%@ include file="/WEB-INF/common/footer.jsp" %>
