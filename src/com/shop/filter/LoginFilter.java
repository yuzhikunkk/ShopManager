package com.shop.filter;

import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * 登录拦截过滤器
 * 未登录用户只能访问登录页、登录接口和静态资源，其余请求一律跳转登录页。
 */
public class LoginFilter implements Filter {

    /** 免登录访问的路径 */
    private static final Set<String> WHITE_LIST = new HashSet<String>(Arrays.asList(
            "/login.jsp", "/login", "/error.jsp"
    ));

    /** 免登录访问的静态资源前缀 */
    private static final String[] STATIC_PREFIX = {"/static/"};

    @Override
    public void init(FilterConfig filterConfig) {
        // 无需初始化参数
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path = req.getRequestURI().substring(req.getContextPath().length());

        // 放行登录页、登录接口与静态资源
        if (isWhiteList(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        Object loginUser = session == null ? null : session.getAttribute("loginUser");

        if (loginUser == null) {
            // 未登录：普通请求跳转登录页，异步请求返回 401
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/login.jsp?msg=timeout");
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean isWhiteList(String path) {
        if (WHITE_LIST.contains(path)) {
            return true;
        }
        for (String prefix : STATIC_PREFIX) {
            if (path.startsWith(prefix)) {
                return true;
            }
        }
        return false;
    }

    @Override
    public void destroy() {
        // 无需释放资源
    }
}
