package com.shop.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.shop.entity.Supplier;
import com.shop.util.DBUtil;

/**
 * 供应商管理：查询 / 新增 / 修改 / 删除
 */
@WebServlet("/supplier")
public class SupplierServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "list";
        }
        try {
            if ("delete".equals(action)) {
                delete(request, response);
            } else {
                list(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("供应商操作失败", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        try {
            if ("add".equals(action)) {
                add(request, response);
            } else if ("update".equals(action)) {
                update(request, response);
            } else {
                list(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("供应商操作失败", e);
        }
    }

    /** 查询全部供应商，支持按名称模糊查询 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String keyword = trim(request.getParameter("keyword"));

        String sql = "SELECT id, name, contact, phone, address, remark, create_time "
                + "FROM supplier WHERE 1 = 1 ";
        if (!keyword.isEmpty()) {
            sql += "AND name LIKE ? ";
        }
        sql += "ORDER BY id";

        List<Supplier> supplierList = new ArrayList<Supplier>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (!keyword.isEmpty()) {
                ps.setString(1, "%" + keyword + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Supplier s = new Supplier();
                    s.setId(rs.getInt("id"));
                    s.setName(rs.getString("name"));
                    s.setContact(rs.getString("contact"));
                    s.setPhone(rs.getString("phone"));
                    s.setAddress(rs.getString("address"));
                    s.setRemark(rs.getString("remark"));
                    s.setCreateTime(rs.getTimestamp("create_time"));
                    supplierList.add(s);
                }
            }
        }
        request.setAttribute("supplierList", supplierList);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/supplier.jsp").forward(request, response);
    }

    private void add(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String name = trim(request.getParameter("name"));
        if (name.isEmpty()) {
            flash(request, "供应商名称不能为空");
            response.sendRedirect(request.getContextPath() + "/supplier?action=list");
            return;
        }

        String sql = "INSERT INTO supplier (name, contact, phone, address, remark) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, trim(request.getParameter("contact")));
            ps.setString(3, trim(request.getParameter("phone")));
            ps.setString(4, trim(request.getParameter("address")));
            ps.setString(5, trim(request.getParameter("remark")));
            ps.executeUpdate();
        }
        flash(request, "供应商【" + name + "】新增成功");
        response.sendRedirect(request.getContextPath() + "/supplier?action=list");
    }

    private void update(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);
        String name = trim(request.getParameter("name"));
        if (id <= 0 || name.isEmpty()) {
            flash(request, "修改失败：参数不完整");
            response.sendRedirect(request.getContextPath() + "/supplier?action=list");
            return;
        }

        String sql = "UPDATE supplier SET name = ?, contact = ?, phone = ?, address = ?, remark = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, trim(request.getParameter("contact")));
            ps.setString(3, trim(request.getParameter("phone")));
            ps.setString(4, trim(request.getParameter("address")));
            ps.setString(5, trim(request.getParameter("remark")));
            ps.setInt(6, id);
            ps.executeUpdate();
        }
        flash(request, "供应商修改成功");
        response.sendRedirect(request.getContextPath() + "/supplier?action=list");
    }

    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        // 已被入库单引用的供应商不允许删除
        String checkSql = "SELECT COUNT(*) FROM stock_in WHERE supplier_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    flash(request, "该供应商已有 " + rs.getInt(1) + " 张入库单，不能删除");
                    response.sendRedirect(request.getContextPath() + "/supplier?action=list");
                    return;
                }
            }
        }

        String sql = "DELETE FROM supplier WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        flash(request, "供应商删除成功");
        response.sendRedirect(request.getContextPath() + "/supplier?action=list");
    }

    private void flash(HttpServletRequest request, String msg) {
        request.getSession().setAttribute("msg", msg);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }
}
