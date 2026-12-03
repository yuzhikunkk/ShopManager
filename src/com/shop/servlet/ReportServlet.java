package com.shop.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.shop.util.DBUtil;

/**
 * 报表统计：
 * 1. 收支利润报表：总收入、总支出、净利润
 * 2. 出入库台账报表：指定时间段的入库、出库明细汇总
 */
@WebServlet("/report")
public class ReportServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        dispatch(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        dispatch(request, response);
    }

    private void dispatch(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "profit";
        }
        try {
            if ("stock".equals(action)) {
                stockReport(request, response);
            } else {
                profitReport(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("报表统计失败", e);
        }
    }

    /** 收支利润报表 */
    private void profitReport(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String startDate = dateOrDefault(request.getParameter("startDate"), firstDayOfMonth());
        String endDate = dateOrDefault(request.getParameter("endDate"), today());

        Timestamp start = Timestamp.valueOf(startDate + " 00:00:00");
        Timestamp end = Timestamp.valueOf(endDate + " 23:59:59");

        BigDecimal totalIncome = BigDecimal.ZERO;
        BigDecimal totalExpense = BigDecimal.ZERO;
        List<Map<String, Object>> summaryList = new ArrayList<Map<String, Object>>();

        try (Connection conn = DBUtil.getConnection()) {
            String sumSql = "SELECT IFNULL(SUM(CASE WHEN type = '收入' THEN amount ELSE 0 END), 0) AS income, "
                    + "IFNULL(SUM(CASE WHEN type = '支出' THEN amount ELSE 0 END), 0) AS expense "
                    + "FROM finance WHERE create_time BETWEEN ? AND ?";
            try (PreparedStatement ps = conn.prepareStatement(sumSql)) {
                ps.setTimestamp(1, start);
                ps.setTimestamp(2, end);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        totalIncome = rs.getBigDecimal("income");
                        totalExpense = rs.getBigDecimal("expense");
                    }
                }
            }

            String groupSql = "SELECT type, biz_type, COUNT(*) AS cnt, SUM(amount) AS total "
                    + "FROM finance WHERE create_time BETWEEN ? AND ? "
                    + "GROUP BY type, biz_type ORDER BY type DESC, total DESC";
            try (PreparedStatement ps = conn.prepareStatement(groupSql)) {
                ps.setTimestamp(1, start);
                ps.setTimestamp(2, end);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new LinkedHashMap<String, Object>();
                        row.put("type", rs.getString("type"));
                        row.put("bizType", rs.getString("biz_type"));
                        row.put("count", rs.getInt("cnt"));
                        row.put("amount", rs.getBigDecimal("total"));
                        summaryList.add(row);
                    }
                }
            }
        }

        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("totalIncome", totalIncome);
        request.setAttribute("totalExpense", totalExpense);
        request.setAttribute("netProfit", totalIncome.subtract(totalExpense));
        request.setAttribute("summaryList", summaryList);
        request.setAttribute("reportType", "profit");
        request.getRequestDispatcher("/report.jsp").forward(request, response);
    }

    /** 出入库台账报表 */
    private void stockReport(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String startDate = dateOrDefault(request.getParameter("startDate"), firstDayOfMonth());
        String endDate = dateOrDefault(request.getParameter("endDate"), today());

        Timestamp start = Timestamp.valueOf(startDate + " 00:00:00");
        Timestamp end = Timestamp.valueOf(endDate + " 23:59:59");

        List<Map<String, Object>> inList = new ArrayList<Map<String, Object>>();
        List<Map<String, Object>> outList = new ArrayList<Map<String, Object>>();
        BigDecimal inTotal = BigDecimal.ZERO;
        BigDecimal outTotal = BigDecimal.ZERO;

        try (Connection conn = DBUtil.getConnection()) {

            String inSql = "SELECT si.in_no, si.in_time, s.name AS supplier_name, "
                    + "g.name AS goods_name, g.spec, i.quantity, i.price, i.amount "
                    + "FROM stock_in_item i "
                    + "JOIN stock_in si ON i.stock_in_id = si.id "
                    + "LEFT JOIN supplier s ON si.supplier_id = s.id "
                    + "LEFT JOIN goods g ON i.goods_id = g.id "
                    + "WHERE si.in_time BETWEEN ? AND ? ORDER BY si.in_time DESC, i.id";
            try (PreparedStatement ps = conn.prepareStatement(inSql)) {
                ps.setTimestamp(1, start);
                ps.setTimestamp(2, end);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new LinkedHashMap<String, Object>();
                        row.put("no", rs.getString("in_no"));
                        row.put("time", rs.getTimestamp("in_time"));
                        row.put("partner", rs.getString("supplier_name"));
                        row.put("goodsName", rs.getString("goods_name"));
                        row.put("spec", rs.getString("spec"));
                        row.put("quantity", rs.getInt("quantity"));
                        row.put("price", rs.getBigDecimal("price"));
                        row.put("amount", rs.getBigDecimal("amount"));
                        inList.add(row);
                        inTotal = inTotal.add(rs.getBigDecimal("amount"));
                    }
                }
            }

            String outSql = "SELECT so.out_no, so.out_type, so.out_time, "
                    + "g.name AS goods_name, g.spec, i.quantity, i.price, i.amount "
                    + "FROM stock_out_item i "
                    + "JOIN stock_out so ON i.stock_out_id = so.id "
                    + "LEFT JOIN goods g ON i.goods_id = g.id "
                    + "WHERE so.out_time BETWEEN ? AND ? ORDER BY so.out_time DESC, i.id";
            try (PreparedStatement ps = conn.prepareStatement(outSql)) {
                ps.setTimestamp(1, start);
                ps.setTimestamp(2, end);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new LinkedHashMap<String, Object>();
                        row.put("no", rs.getString("out_no"));
                        row.put("time", rs.getTimestamp("out_time"));
                        row.put("partner", rs.getString("out_type"));
                        row.put("goodsName", rs.getString("goods_name"));
                        row.put("spec", rs.getString("spec"));
                        row.put("quantity", rs.getInt("quantity"));
                        row.put("price", rs.getBigDecimal("price"));
                        row.put("amount", rs.getBigDecimal("amount"));
                        outList.add(row);
                        outTotal = outTotal.add(rs.getBigDecimal("amount"));
                    }
                }
            }
        }

        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("inList", inList);
        request.setAttribute("outList", outList);
        request.setAttribute("inTotal", inTotal);
        request.setAttribute("outTotal", outTotal);
        request.setAttribute("reportType", "stock");
        request.getRequestDispatcher("/report.jsp").forward(request, response);
    }

    private String firstDayOfMonth() {
        return new SimpleDateFormat("yyyy-MM-01").format(new Date());
    }

    private String today() {
        return new SimpleDateFormat("yyyy-MM-dd").format(new Date());
    }

    /** 校验日期格式，非法时使用默认值 */
    private String dateOrDefault(String value, String defaultValue) {
        if (value == null || value.trim().isEmpty()) {
            return defaultValue;
        }
        try {
            new SimpleDateFormat("yyyy-MM-dd").parse(value.trim());
            return value.trim();
        } catch (Exception e) {
            return defaultValue;
        }
    }
}
