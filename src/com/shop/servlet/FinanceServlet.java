package com.shop.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.shop.entity.Finance;
import com.shop.util.DBUtil;

/**
 * 收支记账：
 * 1. 收支流水台账（按时间段、收支类型查询）
 * 2. 手动录入房租、水电、其他杂项收支
 */
@WebServlet("/finance")
public class FinanceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            list(request, response);
        } catch (SQLException e) {
            throw new ServletException("收支查询失败", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            if ("add".equals(request.getParameter("action"))) {
                add(request, response);
            } else {
                list(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("收支操作失败", e);
        }
    }

    /** 收支流水查询 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String startDate = trim(request.getParameter("startDate"));
        String endDate = trim(request.getParameter("endDate"));
        String type = trim(request.getParameter("type"));

        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        List<Object> params = new ArrayList<Object>();

        if (!startDate.isEmpty()) {
            where.append(" AND create_time >= ? ");
            params.add(Timestamp.valueOf(startDate + " 00:00:00"));
        }
        if (!endDate.isEmpty()) {
            where.append(" AND create_time <= ? ");
            params.add(Timestamp.valueOf(endDate + " 23:59:59"));
        }
        if (Finance.TYPE_INCOME.equals(type) || Finance.TYPE_EXPENSE.equals(type)) {
            where.append(" AND type = ? ");
            params.add(type);
        } else {
            type = "";
        }

        String sql = "SELECT id, type, amount, source, biz_type, ref_id, remark, create_time "
                + "FROM finance" + where + " ORDER BY create_time DESC, id DESC";

        List<Finance> financeList = new ArrayList<Finance>();
        BigDecimal totalIncome = BigDecimal.ZERO;
        BigDecimal totalExpense = BigDecimal.ZERO;

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int index = 1;
            for (Object param : params) {
                ps.setObject(index++, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Finance f = new Finance();
                    f.setId(rs.getInt("id"));
                    f.setType(rs.getString("type"));
                    f.setAmount(rs.getBigDecimal("amount"));
                    f.setSource(rs.getString("source"));
                    f.setBizType(rs.getString("biz_type"));
                    f.setRefId((Integer) rs.getObject("ref_id"));
                    f.setRemark(rs.getString("remark"));
                    f.setCreateTime(rs.getTimestamp("create_time"));
                    financeList.add(f);

                    if (Finance.TYPE_INCOME.equals(f.getType())) {
                        totalIncome = totalIncome.add(f.getAmount());
                    } else {
                        totalExpense = totalExpense.add(f.getAmount());
                    }
                }
            }
        }

        request.setAttribute("financeList", financeList);
        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("type", type);
        request.setAttribute("totalIncome", totalIncome);
        request.setAttribute("totalExpense", totalExpense);
        request.setAttribute("netProfit", totalIncome.subtract(totalExpense));
        request.getRequestDispatcher("/finance.jsp").forward(request, response);
    }

    /** 手动新增收支 */
    private void add(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String type = trim(request.getParameter("type"));
        String bizType = trim(request.getParameter("bizType"));
        String remark = trim(request.getParameter("remark"));
        BigDecimal amount = parseDecimal(request.getParameter("amount"));

        if (!Finance.TYPE_INCOME.equals(type) && !Finance.TYPE_EXPENSE.equals(type)) {
            flash(request, "请选择收支类型");
            response.sendRedirect(request.getContextPath() + "/finance?action=list");
            return;
        }
        if (amount.compareTo(BigDecimal.ZERO) <= 0) {
            flash(request, "金额必须大于 0");
            response.sendRedirect(request.getContextPath() + "/finance?action=list");
            return;
        }
        if (bizType.isEmpty()) {
            bizType = "其他";
        }

        String sql = "INSERT INTO finance (type, amount, source, biz_type, remark, create_time) "
                + "VALUES (?, ?, '手动', ?, ?, NOW())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, type);
            ps.setBigDecimal(2, amount);
            ps.setString(3, bizType);
            ps.setString(4, remark);
            ps.executeUpdate();
        }
        flash(request, "手动" + type + "记录添加成功");
        response.sendRedirect(request.getContextPath() + "/finance?action=list");
    }

    private void flash(HttpServletRequest request, String msg) {
        request.getSession().setAttribute("msg", msg);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private BigDecimal parseDecimal(String value) {
        try {
            return new BigDecimal(value.trim());
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }
}
