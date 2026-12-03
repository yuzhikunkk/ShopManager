<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, java.sql.*, java.text.SimpleDateFormat, com.shop.util.DBUtil" %>
<%
    com.shop.entity.User currentUser = (com.shop.entity.User) session.getAttribute("loginUser");

    int goodsCount = 0;
    int categoryCount = 0;
    int supplierCount = 0;
    int warnCount = 0;
    BigDecimal monthIncome = BigDecimal.ZERO;
    BigDecimal monthExpense = BigDecimal.ZERO;
    List<Map<String, Object>> warnGoods = new ArrayList<Map<String, Object>>();
    List<Map<String, Object>> recentFinance = new ArrayList<Map<String, Object>>();

    try (Connection conn = DBUtil.getConnection()) {
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM goods")) {
            if (rs.next()) {
                goodsCount = rs.getInt(1);
            }
        }
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM goods_category")) {
            if (rs.next()) {
                categoryCount = rs.getInt(1);
            }
        }
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM supplier")) {
            if (rs.next()) {
                supplierCount = rs.getInt(1);
            }
        }
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM goods WHERE stock <= warn_stock")) {
            if (rs.next()) {
                warnCount = rs.getInt(1);
            }
        }

        String monthSql = "SELECT "
                + "IFNULL(SUM(CASE WHEN type = '收入' THEN amount ELSE 0 END), 0) AS income, "
                + "IFNULL(SUM(CASE WHEN type = '支出' THEN amount ELSE 0 END), 0) AS expense "
                + "FROM finance WHERE create_time >= DATE_FORMAT(CURDATE(), '%Y-%m-01')";
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(monthSql)) {
            if (rs.next()) {
                monthIncome = rs.getBigDecimal("income");
                monthExpense = rs.getBigDecimal("expense");
            }
        }

        String warnSql = "SELECT g.name, g.spec, g.stock, g.warn_stock, c.name AS category_name "
                + "FROM goods g LEFT JOIN goods_category c ON g.category_id = c.id "
                + "WHERE g.stock <= g.warn_stock ORDER BY g.stock";
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(warnSql)) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<String, Object>();
                row.put("name", rs.getString("name"));
                row.put("spec", rs.getString("spec"));
                row.put("stock", rs.getInt("stock"));
                row.put("warnStock", rs.getInt("warn_stock"));
                row.put("categoryName", rs.getString("category_name"));
                warnGoods.add(row);
            }
        }

        String recentSql = "SELECT type, amount, biz_type, source, create_time "
                + "FROM finance ORDER BY create_time DESC, id DESC LIMIT 5";
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(recentSql)) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<String, Object>();
                row.put("type", rs.getString("type"));
                row.put("amount", rs.getBigDecimal("amount"));
                row.put("bizType", rs.getString("biz_type"));
                row.put("source", rs.getString("source"));
                row.put("createTime", rs.getTimestamp("create_time"));
                recentFinance.add(row);
            }
        }
    } catch (Exception e) {
        request.setAttribute("dbError", e.getMessage());
    }

    BigDecimal monthProfit = monthIncome.subtract(monthExpense);
    int warnPercent = goodsCount > 0 ? (int) Math.round(warnCount * 100.0 / goodsCount) : 0;

    BigDecimal maxFlow = monthIncome.max(monthExpense);
    int incomeWidth = 0;
    int expenseWidth = 0;
    int profitWidth = 0;
    if (maxFlow.compareTo(BigDecimal.ZERO) > 0) {
        incomeWidth = monthIncome.multiply(new BigDecimal(100))
                .divide(maxFlow, 0, BigDecimal.ROUND_HALF_UP).intValue();
        expenseWidth = monthExpense.multiply(new BigDecimal(100))
                .divide(maxFlow, 0, BigDecimal.ROUND_HALF_UP).intValue();
        profitWidth = monthProfit.abs().multiply(new BigDecimal(100))
                .divide(maxFlow, 0, BigDecimal.ROUND_HALF_UP).intValue();
        if (profitWidth > 100) {
            profitWidth = 100;
        }
    }

    int hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
    String greeting = hour < 6 ? "凌晨好" : hour < 12 ? "上午好" : hour < 18 ? "下午好" : "晚上好";
    String userName = currentUser == null ? "管理员"
            : (currentUser.getRealName() == null || currentUser.getRealName().isEmpty()
                ? currentUser.getUsername() : currentUser.getRealName());

    SimpleDateFormat flowSdf = new SimpleDateFormat("MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>经营概览 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">

    <% if (request.getAttribute("dbError") != null) { %>
        <div class="alert alert-error">数据库连接异常：<%= request.getAttribute("dbError") %></div>
    <% } %>

    <!-- 欢迎横幅 -->
    <div class="hero">
        <h2><%= greeting %>，<%= userName %></h2>
        <p>这是店铺当前的经营概览。库存、收支与单据状态都在下方汇总，库存不足的商品会优先提示。</p>
        <div class="hero-tags">
            <span class="hero-tag">商品 <b><%= goodsCount %></b> 款</span>
            <span class="hero-tag">供应商 <b><%= supplierCount %></b> 家</span>
            <span class="hero-tag">本月收入 <b>￥<%= monthIncome %></b></span>
            <span class="hero-tag">本月支出 <b>￥<%= monthExpense %></b></span>
            <span class="hero-tag">库存预警 <b><%= warnCount %></b> 款</span>
        </div>
    </div>

    <!-- 核心指标 -->
    <div class="stat-grid">
        <div class="stat-card">
            <div class="stat-icon">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M21 8 12 3 3 8v8l9 5 9-5z"/>
                    <path d="M3 8l9 5 9-5"/>
                    <path d="M12 13v8"/>
                </svg>
            </div>
            <div class="label">商品总数</div>
            <div class="value"><%= goodsCount %></div>
            <div class="stat-foot">覆盖 <%= categoryCount %> 个商品分类</div>
        </div>

        <div class="stat-card income">
            <div class="stat-icon green">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 20V5"/>
                    <path d="m6 11 6-6 6 6"/>
                </svg>
            </div>
            <div class="label">本月总收入</div>
            <div class="value">￥<%= monthIncome %></div>
            <div class="stat-foot">销售出库自动计入</div>
        </div>

        <div class="stat-card expense">
            <div class="stat-icon red">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 4v15"/>
                    <path d="m6 13 6 6 6-6"/>
                </svg>
            </div>
            <div class="label">本月总支出</div>
            <div class="value">￥<%= monthExpense %></div>
            <div class="stat-foot">采购入库与手动支出</div>
        </div>

        <div class="stat-card warn">
            <div class="stat-icon amber">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 3 2.5 20h19z"/>
                    <path d="M12 9v5"/>
                    <path d="M12 17.2v.1"/>
                </svg>
            </div>
            <div class="label">库存预警</div>
            <div class="value"><%= warnCount %></div>
            <div class="stat-foot">库存已低于预警值</div>
        </div>
    </div>

    <!-- 主体区域 -->
    <div class="dash-grid">

        <div class="dash-col">

            <!-- 收支对比 -->
            <div class="card">
                <div class="card-title">
                    <span>本月收支对比</span>
                    <a class="btn btn-sm" href="${pageContext.request.contextPath}/finance?action=list">查看流水</a>
                </div>

                <div class="bar-row">
                    <span class="bar-label">收入</span>
                    <div class="bar"><i class="green" style="width: <%= incomeWidth %>%;"></i></div>
                    <span class="bar-amount" style="color: var(--success);">￥<%= monthIncome %></span>
                </div>
                <div class="bar-row">
                    <span class="bar-label">支出</span>
                    <div class="bar"><i class="red" style="width: <%= expenseWidth %>%;"></i></div>
                    <span class="bar-amount" style="color: var(--danger);">￥<%= monthExpense %></span>
                </div>
                <div class="bar-row">
                    <span class="bar-label">净利润</span>
                    <div class="bar">
                        <i class="<%= monthProfit.compareTo(BigDecimal.ZERO) >= 0 ? "green" : "red" %>"
                           style="width: <%= profitWidth %>%;"></i>
                    </div>
                    <span class="bar-amount" style="color: <%= monthProfit.compareTo(BigDecimal.ZERO) >= 0 ? "var(--success)" : "var(--danger)" %>;">
                        ￥<%= monthProfit %>
                    </span>
                </div>
            </div>

            <!-- 库存预警 -->
            <div class="card">
                <div class="card-title">
                    <span>库存预警商品</span>
                    <a class="btn btn-sm" href="${pageContext.request.contextPath}/goods?action=list">全部商品</a>
                </div>

                <% if (warnGoods.isEmpty()) { %>
                    <div class="empty">当前没有库存不足的商品，库存状态良好。</div>
                <% } else { %>
                    <table class="table">
                        <thead>
                            <tr>
                                <th>商品名称</th>
                                <th>分类</th>
                                <th>规格</th>
                                <th class="num">库存</th>
                                <th class="num">预警值</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (Map<String, Object> row : warnGoods) { %>
                            <tr class="warn-row">
                                <td><b><%= row.get("name") %></b></td>
                                <td><%= row.get("categoryName") == null ? "未分类" : row.get("categoryName") %></td>
                                <td class="muted"><%= row.get("spec") == null ? "-" : row.get("spec") %></td>
                                <td class="num"><span class="warn-text"><%= row.get("stock") %></span></td>
                                <td class="num"><%= row.get("warnStock") %></td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>

        <div class="dash-col">

            <!-- 库存健康度 -->
            <div class="card">
                <div class="card-title">库存健康度</div>
                <div class="donut-wrap">
                    <div class="donut" style="--p: <%= warnPercent %>;">
                        <div class="donut-inner">
                            <div>
                                <b><%= warnCount %></b>
                                <span>款预警</span>
                            </div>
                        </div>
                    </div>
                    <div class="donut-legend">
                        <div class="legend-item">
                            <span class="legend-dot" style="background: var(--danger);"></span>
                            库存不足 <%= warnCount %> 款
                        </div>
                        <div class="legend-item">
                            <span class="legend-dot" style="background: #e3e6ea;"></span>
                            库存正常 <%= goodsCount - warnCount %> 款
                        </div>
                        <div class="legend-item">
                            <span class="legend-dot" style="background: var(--g500);"></span>
                            预警占比 <%= warnPercent %>%
                        </div>
                    </div>
                </div>
            </div>

            <!-- 最近流水 -->
            <div class="card">
                <div class="card-title">
                    <span>最近收支</span>
                    <a class="btn btn-sm" href="${pageContext.request.contextPath}/finance?action=list">全部</a>
                </div>

                <% if (recentFinance.isEmpty()) { %>
                    <div class="empty">暂无收支记录。</div>
                <% } else { %>
                    <div class="recent-list">
                        <% for (Map<String, Object> row : recentFinance) {
                               boolean isIncome = "收入".equals(row.get("type"));
                        %>
                            <div class="recent-item">
                                <span class="recent-dot <%= isIncome ? "in" : "out" %>"></span>
                                <div class="recent-main">
                                    <div class="t"><%= row.get("bizType") == null ? "其他" : row.get("bizType") %></div>
                                    <div class="s">
                                        <%= row.get("source") %>
                                        · <%= row.get("createTime") == null ? "-" : flowSdf.format((java.util.Date) row.get("createTime")) %>
                                    </div>
                                </div>
                                <span class="recent-amount <%= isIncome ? "in" : "out" %>">
                                    <%= isIncome ? "+" : "-" %>￥<%= row.get("amount") %>
                                </span>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- 快捷入口 -->
    <div class="card" style="margin-top: 18px;">
        <div class="card-title">快捷操作</div>
        <div class="quick-grid">
            <a class="quick-item" href="${pageContext.request.contextPath}/goods?action=list">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 8 12 3 3 8v8l9 5 9-5z"/>
                        <path d="M3 8l9 5 9-5"/>
                    </svg>
                </span>
                <strong>商品档案</strong>
                <span>新增、修改、分页查询商品</span>
            </a>
            <a class="quick-item" href="${pageContext.request.contextPath}/stockIn?action=toAdd">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 3v11"/>
                        <path d="m7 9 5 5 5-5"/>
                        <path d="M4 21h16"/>
                    </svg>
                </span>
                <strong>采购入库</strong>
                <span>选择供应商与多款商品入库</span>
            </a>
            <a class="quick-item" href="${pageContext.request.contextPath}/stockOut?action=toAdd">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 21V10"/>
                        <path d="m7 15 5-5 5 5"/>
                        <path d="M4 3h16"/>
                    </svg>
                </span>
                <strong>销售 / 报损出库</strong>
                <span>扣减库存并自动记账</span>
            </a>
            <a class="quick-item" href="${pageContext.request.contextPath}/finance?action=list">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2.5" y="6" width="19" height="12" rx="2.2"/>
                        <circle cx="12" cy="12" r="2.4"/>
                    </svg>
                </span>
                <strong>收支记账</strong>
                <span>查看流水、录入房租水电</span>
            </a>
            <a class="quick-item" href="${pageContext.request.contextPath}/report?action=profit">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 3v18h18"/>
                        <path d="M7 15v3"/>
                        <path d="M12 9v9"/>
                        <path d="M17 5v13"/>
                    </svg>
                </span>
                <strong>收支利润报表</strong>
                <span>按日期统计收入支出利润</span>
            </a>
            <a class="quick-item" href="${pageContext.request.contextPath}/report?action=stock">
                <span class="quick-icon">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M4 4h16v16H4z"/>
                        <path d="M8 9h8M8 13h8M8 17h5"/>
                    </svg>
                </span>
                <strong>出入库台账</strong>
                <span>查询时间段出入库明细</span>
            </a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/common/footer.jsp" %>
