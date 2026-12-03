<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, java.math.BigDecimal" %>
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
    String reportType = (String) request.getAttribute("reportType");
    if (reportType == null) {
        reportType = "profit";
    }
    String startDate = (String) request.getAttribute("startDate");
    String endDate = (String) request.getAttribute("endDate");
    if (startDate == null) startDate = "";
    if (endDate == null) endDate = "";

    BigDecimal totalIncome = (BigDecimal) request.getAttribute("totalIncome");
    BigDecimal totalExpense = (BigDecimal) request.getAttribute("totalExpense");
    BigDecimal netProfit = (BigDecimal) request.getAttribute("netProfit");
    if (totalIncome == null) totalIncome = BigDecimal.ZERO;
    if (totalExpense == null) totalExpense = BigDecimal.ZERO;
    if (netProfit == null) netProfit = BigDecimal.ZERO;

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> summaryList = (List<Map<String, Object>>) request.getAttribute("summaryList");
    if (summaryList == null) summaryList = new ArrayList<Map<String, Object>>();

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> inList = (List<Map<String, Object>>) request.getAttribute("inList");
    if (inList == null) inList = new ArrayList<Map<String, Object>>();
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> outList = (List<Map<String, Object>>) request.getAttribute("outList");
    if (outList == null) outList = new ArrayList<Map<String, Object>>();
    BigDecimal inTotal = (BigDecimal) request.getAttribute("inTotal");
    BigDecimal outTotal = (BigDecimal) request.getAttribute("outTotal");
    if (inTotal == null) inTotal = BigDecimal.ZERO;
    if (outTotal == null) outTotal = BigDecimal.ZERO;

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>报表统计 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">报表统计 <small>收支利润报表 · 出入库台账报表</small></div>

    <!-- 报表切换 -->
    <div class="card" style="padding:12px 20px;">
        <div class="form-actions" style="margin:0;">
            <a class="btn <%= "profit".equals(reportType) ? "btn-primary" : "" %>"
               href="${pageContext.request.contextPath}/report?action=profit">收支利润报表</a>
            <a class="btn <%= "stock".equals(reportType) ? "btn-primary" : "" %>"
               href="${pageContext.request.contextPath}/report?action=stock">出入库台账报表</a>
        </div>
    </div>

    <!-- 日期条件 -->
    <div class="card">
        <form class="inline-form" action="${pageContext.request.contextPath}/report" method="get">
            <input type="hidden" name="action" value="<%= reportType %>">
            <div class="form-group">
                <label>开始日期</label>
                <input type="date" name="startDate" value="<%= esc(startDate) %>" required>
            </div>
            <div class="form-group">
                <label>结束日期</label>
                <input type="date" name="endDate" value="<%= esc(endDate) %>" required>
            </div>
            <button type="submit" class="btn btn-primary">统计</button>
        </form>
    </div>

    <% if ("profit".equals(reportType)) { %>

        <!-- 收支利润报表 -->
        <div class="stat-grid">
            <div class="stat-card income">
                <div class="label">总收入</div>
                <div class="value">￥<%= totalIncome %></div>
            </div>
            <div class="stat-card expense">
                <div class="label">总支出</div>
                <div class="value">￥<%= totalExpense %></div>
            </div>
            <div class="stat-card">
                <div class="label">净利润（收入 - 支出）</div>
                <div class="value" style="color:<%= netProfit.compareTo(BigDecimal.ZERO) >= 0 ? "#1e8e4e" : "#c0392b" %>;">
                    ￥<%= netProfit %>
                </div>
            </div>
        </div>

        <div class="card">
            <div class="card-title">收支分类汇总（<%= esc(startDate) %> 至 <%= esc(endDate) %>）</div>
            <% if (summaryList.isEmpty()) { %>
                <div class="empty">该时间段内没有收支记录。</div>
            <% } else { %>
                <table class="table">
                    <thead>
                        <tr>
                            <th style="width:110px;">收支类型</th>
                            <th>业务类型</th>
                            <th class="num" style="width:120px;">笔数</th>
                            <th class="num" style="width:170px;">金额合计（元）</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Map<String, Object> row : summaryList) {
                           String rowType = (String) row.get("type");
                    %>
                        <tr>
                            <td>
                                <span class="badge <%= "收入".equals(rowType) ? "badge-sale" : "badge-loss" %>">
                                    <%= esc(rowType) %>
                                </span>
                            </td>
                            <td><%= row.get("bizType") == null ? "其他" : esc((String) row.get("bizType")) %></td>
                            <td class="num"><%= row.get("count") %></td>
                            <td class="num"><b><%= row.get("amount") %></b></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

    <% } else { %>

        <!-- 出入库台账 -->
        <div class="stat-grid">
            <div class="stat-card income">
                <div class="label">入库金额合计</div>
                <div class="value">￥<%= inTotal %></div>
            </div>
            <div class="stat-card expense">
                <div class="label">出库金额合计</div>
                <div class="value">￥<%= outTotal %></div>
            </div>
            <div class="stat-card">
                <div class="label">入库 / 出库明细条数</div>
                <div class="value"><%= inList.size() %> / <%= outList.size() %></div>
            </div>
        </div>

        <div class="card">
            <div class="card-title">入库明细（<%= esc(startDate) %> 至 <%= esc(endDate) %>，共 <%= inList.size() %> 条）</div>
            <% if (inList.isEmpty()) { %>
                <div class="empty">该时间段内没有入库记录。</div>
            <% } else { %>
                <table class="table">
                    <thead>
                        <tr>
                            <th>入库单号</th>
                            <th>入库时间</th>
                            <th>供应商</th>
                            <th>商品</th>
                            <th>规格</th>
                            <th class="num">数量</th>
                            <th class="num">单价</th>
                            <th class="num">金额（元）</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Map<String, Object> row : inList) { %>
                        <tr>
                            <td><b><%= esc((String) row.get("no")) %></b></td>
                            <td class="muted"><%= row.get("time") == null ? "-" : sdf.format((Date) row.get("time")) %></td>
                            <td><%= row.get("partner") == null ? "-" : esc((String) row.get("partner")) %></td>
                            <td><%= row.get("goodsName") == null ? "-" : esc((String) row.get("goodsName")) %></td>
                            <td class="muted"><%= row.get("spec") == null || "".equals(row.get("spec")) ? "-" : esc((String) row.get("spec")) %></td>
                            <td class="num"><%= row.get("quantity") %></td>
                            <td class="num"><%= row.get("price") %></td>
                            <td class="num"><%= row.get("amount") %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <div class="total-line">入库合计：<b>￥<%= inTotal %></b></div>
            <% } %>
        </div>

        <div class="card">
            <div class="card-title">出库明细（<%= esc(startDate) %> 至 <%= esc(endDate) %>，共 <%= outList.size() %> 条）</div>
            <% if (outList.isEmpty()) { %>
                <div class="empty">该时间段内没有出库记录。</div>
            <% } else { %>
                <table class="table">
                    <thead>
                        <tr>
                            <th>出库单号</th>
                            <th>出库时间</th>
                            <th>出库类型</th>
                            <th>商品</th>
                            <th>规格</th>
                            <th class="num">数量</th>
                            <th class="num">单价</th>
                            <th class="num">金额（元）</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Map<String, Object> row : outList) {
                           String partner = (String) row.get("partner");
                    %>
                        <tr>
                            <td><b><%= esc((String) row.get("no")) %></b></td>
                            <td class="muted"><%= row.get("time") == null ? "-" : sdf.format((Date) row.get("time")) %></td>
                            <td>
                                <span class="badge <%= "销售出库".equals(partner) ? "badge-sale" : "badge-loss" %>">
                                    <%= esc(partner) %>
                                </span>
                            </td>
                            <td><%= row.get("goodsName") == null ? "-" : esc((String) row.get("goodsName")) %></td>
                            <td class="muted"><%= row.get("spec") == null || "".equals(row.get("spec")) ? "-" : esc((String) row.get("spec")) %></td>
                            <td class="num"><%= row.get("quantity") %></td>
                            <td class="num"><%= row.get("price") %></td>
                            <td class="num"><%= row.get("amount") %></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <div class="total-line">出库合计：<b>￥<%= outTotal %></b></div>
            <% } %>
        </div>

    <% } %>
</div>
<%@ include file="/WEB-INF/common/footer.jsp" %>
