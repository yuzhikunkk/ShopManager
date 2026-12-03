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

import com.shop.entity.GoodsCategory;
import com.shop.util.DBUtil;

/**
 * 商品分类管理：查询 / 新增 / 修改 / 删除
 */
@WebServlet("/category")
public class CategoryServlet extends HttpServlet {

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
            throw new ServletException("分类操作失败", e);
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
            throw new ServletException("分类操作失败", e);
        }
    }

    /** 查询全部分类，并统计每个分类下的商品数量 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String sql = "SELECT c.id, c.name, c.remark, c.create_time, "
                + "(SELECT COUNT(*) FROM goods g WHERE g.category_id = c.id) AS goods_count "
                + "FROM goods_category c ORDER BY c.id";

        List<GoodsCategory> categoryList = new ArrayList<GoodsCategory>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                GoodsCategory c = new GoodsCategory();
                c.setId(rs.getInt("id"));
                c.setName(rs.getString("name"));
                c.setRemark(rs.getString("remark"));
                c.setCreateTime(rs.getTimestamp("create_time"));
                c.setGoodsCount(rs.getInt("goods_count"));
                categoryList.add(c);
            }
        }
        request.setAttribute("categoryList", categoryList);
        request.getRequestDispatcher("/category.jsp").forward(request, response);
    }

    private void add(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String name = trim(request.getParameter("name"));
        String remark = trim(request.getParameter("remark"));

        if (name.isEmpty()) {
            flash(request, "分类名称不能为空");
            response.sendRedirect(request.getContextPath() + "/category?action=list");
            return;
        }

        String sql = "INSERT INTO goods_category (name, remark) VALUES (?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, remark);
            ps.executeUpdate();
        }
        flash(request, "分类【" + name + "】新增成功");
        response.sendRedirect(request.getContextPath() + "/category?action=list");
    }

    private void update(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);
        String name = trim(request.getParameter("name"));
        String remark = trim(request.getParameter("remark"));

        if (id <= 0 || name.isEmpty()) {
            flash(request, "修改失败：参数不完整");
            response.sendRedirect(request.getContextPath() + "/category?action=list");
            return;
        }

        String sql = "UPDATE goods_category SET name = ?, remark = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, remark);
            ps.setInt(3, id);
            ps.executeUpdate();
        }
        flash(request, "分类修改成功");
        response.sendRedirect(request.getContextPath() + "/category?action=list");
    }

    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        // 校验：分类下存在商品时禁止删除，保证数据完整性
        String checkSql = "SELECT COUNT(*) FROM goods WHERE category_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    flash(request, "该分类下还有 " + rs.getInt(1) + " 件商品，不能删除");
                    response.sendRedirect(request.getContextPath() + "/category?action=list");
                    return;
                }
            }
        }

        String sql = "DELETE FROM goods_category WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        flash(request, "分类删除成功");
        response.sendRedirect(request.getContextPath() + "/category?action=list");
    }

    /** 将提示消息放入 session，重定向后由页面显示一次 */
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
