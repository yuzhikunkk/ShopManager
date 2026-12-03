<%@ page pageEncoding="UTF-8" %>
<%--
    公共布局头部：左侧导航栏 + 顶部工具栏（非登录页面使用）
    使用方式：<%@ include file="/WEB-INF/common/nav.jsp" %>
    页面结尾需配合 include footer.jsp 闭合布局
--%>
<%
    com.shop.entity.User navUser = (com.shop.entity.User) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    String currentUri = request.getRequestURI();

    String navName = "";
    String navAccount = "";
    String navInitial = "U";
    if (navUser != null) {
        navName = navUser.getRealName() == null ? "" : navUser.getRealName();
        navAccount = navUser.getUsername() == null ? "" : navUser.getUsername();
        if (!navName.isEmpty()) {
            navInitial = navName.substring(0, 1);
        } else if (!navAccount.isEmpty()) {
            navInitial = navAccount.substring(0, 1).toUpperCase();
        }
    }

    String navDate = new java.text.SimpleDateFormat("yyyy年MM月dd日").format(new java.util.Date());

    boolean isIndex = currentUri.endsWith("/index.jsp") || currentUri.endsWith(ctxPath + "/");
    boolean isGoods = currentUri.indexOf("/goods") >= 0;
    boolean isCategory = currentUri.indexOf("/category") >= 0;
    boolean isSupplier = currentUri.indexOf("/supplier") >= 0;
    boolean isStockIn = currentUri.indexOf("/stockIn") >= 0;
    boolean isStockOut = currentUri.indexOf("/stockOut") >= 0;
    boolean isFinance = currentUri.indexOf("/finance") >= 0;
    boolean isReport = currentUri.indexOf("/report") >= 0;
%>
<div class="layout">

    <aside class="sidebar" id="sidebar">
        <div class="sidebar-brand">
            <div class="brand-logo">
                <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 9.5 12 3l9 6.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>
                </svg>
            </div>
            <div class="brand-text">
                店铺管理系统
                <small>SHOP MANAGER</small>
            </div>
        </div>

        <nav class="sidebar-nav">
            <div class="nav-group-title">工作台</div>
            <a class="nav-item <%= isIndex ? "active" : "" %>" href="<%= ctxPath %>/index.jsp">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 9.5 12 3l9 6.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>
                </svg>
                <span>系统首页</span>
            </a>

            <div class="nav-group-title">基础档案</div>
            <a class="nav-item <%= isGoods ? "active" : "" %>" href="<%= ctxPath %>/goods?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M21 8 12 3 3 8v8l9 5 9-5z"/>
                    <path d="M3 8l9 5 9-5"/>
                    <path d="M12 13v8"/>
                </svg>
                <span>商品档案</span>
            </a>
            <a class="nav-item <%= isCategory ? "active" : "" %>" href="<%= ctxPath %>/category?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M20.6 13.4 12 22l-9-9V4h9z"/>
                    <circle cx="7.5" cy="7.5" r="1.4"/>
                </svg>
                <span>商品分类</span>
            </a>
            <a class="nav-item <%= isSupplier ? "active" : "" %>" href="<%= ctxPath %>/supplier?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M2 5h12v11H2z"/>
                    <path d="M14 9h4l3 3v4h-7z"/>
                    <circle cx="6" cy="18.5" r="1.8"/>
                    <circle cx="17.5" cy="18.5" r="1.8"/>
                </svg>
                <span>供应商管理</span>
            </a>

            <div class="nav-group-title">进销存</div>
            <a class="nav-item <%= isStockIn ? "active" : "" %>" href="<%= ctxPath %>/stockIn?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 3v11"/>
                    <path d="m7 9 5 5 5-5"/>
                    <path d="M4 21h16"/>
                </svg>
                <span>采购入库</span>
            </a>
            <a class="nav-item <%= isStockOut ? "active" : "" %>" href="<%= ctxPath %>/stockOut?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 21V10"/>
                    <path d="m7 15 5-5 5 5"/>
                    <path d="M4 3h16"/>
                </svg>
                <span>出库管理</span>
            </a>

            <div class="nav-group-title">财务与报表</div>
            <a class="nav-item <%= isFinance ? "active" : "" %>" href="<%= ctxPath %>/finance?action=list">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="2.5" y="6" width="19" height="12" rx="2.2"/>
                    <circle cx="12" cy="12" r="2.4"/>
                </svg>
                <span>收支记账</span>
            </a>
            <a class="nav-item <%= isReport ? "active" : "" %>" href="<%= ctxPath %>/report?action=profit">
                <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 3v18h18"/>
                    <path d="M7 15v3"/>
                    <path d="M12 9v9"/>
                    <path d="M17 5v13"/>
                </svg>
                <span>报表统计</span>
            </a>
        </nav>

        <div class="sidebar-user">
            <div class="avatar"><%= navInitial %></div>
            <div class="info">
                <div class="name"><%= navName %></div>
                <div class="role"><%= navAccount %></div>
            </div>
            <a class="logout-btn" href="<%= ctxPath %>/logout" title="退出登录">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                    <path d="m16 17 5-5-5-5"/>
                    <path d="M21 12H9"/>
                </svg>
            </a>
        </div>
    </aside>

    <div class="main">
        <header class="topbar">
            <button type="button" class="menu-btn" onclick="toggleSidebar()" aria-label="展开菜单">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="2" stroke-linecap="round">
                    <path d="M4 6h16"/>
                    <path d="M4 12h16"/>
                    <path d="M4 18h16"/>
                </svg>
            </button>
            <div>
                <div class="topbar-title">经营管理控制台</div>
                <div class="topbar-sub">收支 · 库存 · 报表 一体化管理</div>
            </div>
            <div class="topbar-right">
                <span class="chip">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="5" width="18" height="16" rx="2"/>
                        <path d="M8 3v4M16 3v4M3 10h18"/>
                    </svg>
                    <span class="chip-date-text"><%= navDate %></span>
                </span>
                <span class="chip">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="8" r="3.6"/>
                        <path d="M4.5 21a7.5 7.5 0 0 1 15 0"/>
                    </svg>
                    <%= navName %>
                </span>
            </div>
        </header>

        <main class="content">
