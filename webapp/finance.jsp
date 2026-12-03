<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, java.math.BigDecimal, com.shop.entity.Finance" %>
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
    List<Finance> financeList = (List<Finance>) request.getAttribute("financeList");
    if (financeList == null) {
        financeList = new ArrayList<Finance>();
    }
    String startDate = (String) request.getAttribute("startDate");
    String endDate = (String) request.getAttribute("endDate");
    String type = (String) request.getAttribute("type");
    if (startDate == null) startDate = "";
    if (endDate == null) endDate = "";
    if (type == null) type = "";

    BigDecimal totalIncome = (BigDecimal) request.getAttribute("totalIncome");
    BigDecimal totalExpense = (BigDecimal) request.getAttribute("totalExpense");
    BigDecimal netProfit = (BigDecimal) request.getAttribute("netProfit");
    if (totalIncome == null) totalIncome = BigDecimal.ZERO;
    if (totalExpense == null) totalExpense = BigDecimal.ZERO;
    if (netProfit == null) netProfit = BigDecimal.ZERO;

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
<title>收支记账 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">收支记账 <small>收支流水台账 · 手动录入房租水电等杂项</small></div>

    <% if (msg != null) { %>
        <div class="alert alert-success"><%= esc(msg) %></div>
    <% } %>

    <!-- 查询条件 -->
    <div class="card">
        <div class="card-title">流水查询</div>
        <form class="inline-form" action="${pageContext.request.contextPath}/finance" method="get">
            <input type="hidden" name="action" value="list">
            <div class="form-group">
                <label>开始日期</label>
                <input type="date" name="startDate" value="<%= esc(startDate) %>">
            </div>
            <div class="form-group">
                <label>结束日期</label>
                <input type="date" name="endDate" value="<%= esc(endDate) %>">
            </div>
            <div class="form-group">
                <label>收支类型</label>
                <select name="type">
                    <option value="">全部类型</option>
                    <option value="收入" <%= "收入".equals(type) ? "selected" : "" %>>收入</option>
                    <option value="支出" <%= "支出".equals(type) ? "selected" : "" %>>支出</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary">查询</button>
            <a class="btn" href="${pageContext.request.contextPath}/finance?action=list">重置</a>
        </form>
    </div>

    <!-- 汇总 -->
    <div class="stat-grid">
        <div class="stat-card income">
            <div class="label">收入合计</div>
            <div class="value">￥<%= totalIncome %></div>
        </div>
        <div class="stat-card expense">
            <div class="label">支出合计</div>
            <div class="value">￥<%= totalExpense %></div>
        </div>
        <div class="stat-card">
            <div class="label">净额</div>
            <div class="value" style="color:<%= netProfit.compareTo(BigDecimal.ZERO) >= 0 ? "#1e8e4e" : "#c0392b" %>;">
                ￥<%= netProfit %>
            </div>
        </div>
    </div>

    <!-- 手动录入 -->
    <div class="card">
        <div class="card-title">手动新增收支 <span class="muted" style="font-size:12.5px;font-weight:400;">不关联库存，用于房租、水电、其他杂项</span></div>
        <form action="${pageContext.request.contextPath}/finance" method="post">
            <input type="hidden" name="action" value="add">
            <div class="form-grid">
                <div class="form-group">
                    <label>收支类型 <span class="warn-text">*</span></label>
                    <select name="type" required>
                        <option value="支出">支出</option>
                        <option value="收入">收入</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>业务类型</label>
                    <select name="bizType">
                        <option value="房租">房租</option>
                        <option value="水电">水电</option>
                        <option value="工资">工资</option>
                        <option value="运费">运费</option>
                        <option value="其他">其他</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>金额（元） <span class="warn-text">*</span></label>
                    <input type="number" name="amount" step="0.01" min="0.01" required placeholder="0.00">
                </div>
                <div class="form-group">
                    <label>备注</label>
                    <input type="text" name="remark" maxlength="200" placeholder="选填说明">
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary">保存记录</button>
            </div>
        </form>
    </div>

    <!-- 流水列表 -->
    <div class="card">
        <div class="card-title">收支流水台账（共 <%= financeList.size() %> 条）</div>

        <% if (financeList.isEmpty()) { %>
            <div class="empty">当前条件下没有收支记录。</div>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width:150px;">发生时间</th>
                        <th style="width:90px;">类型</th>
                        <th>业务类型</th>
                        <th style="width:90px;">来源</th>
                        <th class="num" style="width:130px;">金额（元）</th>
                        <th style="width:100px;">关联单据</th>
                        <th>备注</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Finance f : financeList) { %>
                    <tr>
                        <td class="muted"><%= f.getCreateTime() == null ? "-" : sdf.format(f.getCreateTime()) %></td>
                        <td>
                            <span class="badge <%= "收入".equals(f.getType()) ? "badge-sale" : "badge-loss" %>">
                                <%= esc(f.getType()) %>
                            </span>
                        </td>
                        <td><%= f.getBizType() == null ? "-" : esc(f.getBizType()) %></td>
                        <td>
                            <span class="badge <%= "自动".equals(f.getSource()) ? "badge-auto" : "badge-manual" %>">
                                <%= esc(f.getSource()) %>
                            </span>
                        </td>
                        <td class="num">
                            <b style="color:<%= "收入".equals(f.getType()) ? "#1e8e4e" : "#c0392b" %>;">
                                <%= "收入".equals(f.getType()) ? "+" : "-" %><%= f.getAmount() %>
                            </b>
                        </td>
                        <td class="muted"><%= f.getRefId() == null ? "-" : "#" + f.getRefId() %></td>
                        <td class="muted"><%= f.getRemark() == null || f.getRemark().isEmpty() ? "-" : esc(f.getRemark()) %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    </div>
</div>
<%@ include file="/WEB-INF/common/footer.jsp" %>
