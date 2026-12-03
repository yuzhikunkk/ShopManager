package com.shop.servlet;

import java.io.IOException;
import java.math.BigDecimal;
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

import com.shop.entity.Goods;
import com.shop.entity.GoodsCategory;
import com.shop.util.DBUtil;

/**
 * 商品档案管理：分页模糊查询 / 新增 / 修改 / 删除
 */
@WebServlet("/goods")
public class GoodsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** 每页显示条数 */
    private static final int PAGE_SIZE = 8;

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
            throw new ServletException("商品操作失败", e);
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
            throw new ServletException("商品操作失败", e);
        }
    }

    /** 分页 + 模糊查询 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String keyword = trim(request.getParameter("keyword"));
        Integer categoryId = null;
        String categoryIdStr = trim(request.getParameter("categoryId"));
        if (!categoryIdStr.isEmpty()) {
            categoryId = parseInt(categoryIdStr, 0);
            if (categoryId <= 0) {
                categoryId = null;
            }
        }

        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        List<Object> params = new ArrayList<Object>();
        if (!keyword.isEmpty()) {
            where.append(" AND g.name LIKE ? ");
            params.add("%" + keyword + "%");
        }
        if (categoryId != null) {
            where.append(" AND g.category_id = ? ");
            params.add(categoryId);
        }

        int page = parseInt(request.getParameter("page"), 1);
        int total = 0;
        int totalPage = 1;

        try (Connection conn = DBUtil.getConnection()) {

            String countSql = "SELECT COUNT(*) FROM goods g" + where;
            try (PreparedStatement ps = conn.prepareStatement(countSql)) {
                bind(ps, params);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        total = rs.getInt(1);
                    }
                }
            }

            totalPage = (total + PAGE_SIZE - 1) / PAGE_SIZE;
            if (totalPage < 1) {
                totalPage = 1;
            }
            if (page < 1) {
                page = 1;
            }
            if (page > totalPage) {
                page = totalPage;
            }

            String dataSql = "SELECT g.id, g.name, g.category_id, g.spec, g.purchase_price, "
                    + "g.sale_price, g.stock, g.warn_stock, g.create_time, c.name AS category_name "
                    + "FROM goods g LEFT JOIN goods_category c ON g.category_id = c.id "
                    + where + " ORDER BY g.id DESC LIMIT ?, ?";

            List<Goods> goodsList = new ArrayList<Goods>();
            try (PreparedStatement ps = conn.prepareStatement(dataSql)) {
                int index = bind(ps, params);
                ps.setInt(index++, (page - 1) * PAGE_SIZE);
                ps.setInt(index, PAGE_SIZE);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Goods g = new Goods();
                        g.setId(rs.getInt("id"));
                        g.setName(rs.getString("name"));
                        g.setCategoryId((Integer) rs.getObject("category_id"));
                        g.setSpec(rs.getString("spec"));
                        g.setPurchasePrice(rs.getBigDecimal("purchase_price"));
                        g.setSalePrice(rs.getBigDecimal("sale_price"));
                        g.setStock(rs.getInt("stock"));
                        g.setWarnStock(rs.getInt("warn_stock"));
                        g.setCreateTime(rs.getTimestamp("create_time"));
                        g.setCategoryName(rs.getString("category_name"));
                        goodsList.add(g);
                    }
                }
            }

            request.setAttribute("categoryList", loadCategories(conn));
            request.setAttribute("goodsList", goodsList);
        }

        request.setAttribute("keyword", keyword);
        request.setAttribute("categoryId", categoryId);
        request.setAttribute("page", page);
        request.setAttribute("totalPage", totalPage);
        request.setAttribute("total", total);
        request.setAttribute("pageSize", PAGE_SIZE);
        request.getRequestDispatcher("/goods.jsp").forward(request, response);
    }

    private void add(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String name = trim(request.getParameter("name"));
        if (name.isEmpty()) {
            flash(request, "商品名称不能为空");
            response.sendRedirect(request.getContextPath() + "/goods?action=list");
            return;
        }

        String sql = "INSERT INTO goods (name, category_id, spec, purchase_price, sale_price, stock, warn_stock) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            setIntOrNull(ps, 2, parseInt(request.getParameter("categoryId"), 0));
            ps.setString(3, trim(request.getParameter("spec")));
            ps.setBigDecimal(4, parseDecimal(request.getParameter("purchasePrice")));
            ps.setBigDecimal(5, parseDecimal(request.getParameter("salePrice")));
            ps.setInt(6, parseInt(request.getParameter("stock"), 0));
            ps.setInt(7, parseInt(request.getParameter("warnStock"), 0));
            ps.executeUpdate();
        }
        flash(request, "商品【" + name + "】新增成功");
        response.sendRedirect(request.getContextPath() + "/goods?action=list");
    }

    private void update(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);
        String name = trim(request.getParameter("name"));
        if (id <= 0 || name.isEmpty()) {
            flash(request, "修改失败：参数不完整");
            response.sendRedirect(request.getContextPath() + "/goods?action=list");
            return;
        }

        String sql = "UPDATE goods SET name = ?, category_id = ?, spec = ?, purchase_price = ?, "
                + "sale_price = ?, stock = ?, warn_stock = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            setIntOrNull(ps, 2, parseInt(request.getParameter("categoryId"), 0));
            ps.setString(3, trim(request.getParameter("spec")));
            ps.setBigDecimal(4, parseDecimal(request.getParameter("purchasePrice")));
            ps.setBigDecimal(5, parseDecimal(request.getParameter("salePrice")));
            ps.setInt(6, parseInt(request.getParameter("stock"), 0));
            ps.setInt(7, parseInt(request.getParameter("warnStock"), 0));
            ps.setInt(8, id);
            ps.executeUpdate();
        }
        flash(request, "商品修改成功");
        response.sendRedirect(request.getContextPath() + "/goods?action=list");
    }

    private void delete(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        // 已有出入库明细的商品不允许删除，避免历史单据失去商品信息
        String checkSql = "SELECT "
                + "(SELECT COUNT(*) FROM stock_in_item WHERE goods_id = ?) + "
                + "(SELECT COUNT(*) FROM stock_out_item WHERE goods_id = ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setInt(1, id);
            ps.setInt(2, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    flash(request, "该商品存在出入库记录，不能删除");
                    response.sendRedirect(request.getContextPath() + "/goods?action=list");
                    return;
                }
            }
        }

        String sql = "DELETE FROM goods WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        flash(request, "商品删除成功");
        response.sendRedirect(request.getContextPath() + "/goods?action=list");
    }

    /** 查询全部分类，供下拉框使用 */
    private List<GoodsCategory> loadCategories(Connection conn) throws SQLException {
        List<GoodsCategory> list = new ArrayList<GoodsCategory>();
        String sql = "SELECT id, name FROM goods_category ORDER BY id";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                GoodsCategory c = new GoodsCategory();
                c.setId(rs.getInt("id"));
                c.setName(rs.getString("name"));
                list.add(c);
            }
        }
        return list;
    }

    /** 按顺序绑定参数，返回下一个参数下标 */
    private int bind(PreparedStatement ps, List<Object> params) throws SQLException {
        int index = 1;
        for (Object param : params) {
            ps.setObject(index++, param);
        }
        return index;
    }

    private void setIntOrNull(PreparedStatement ps, int index, int value) throws SQLException {
        if (value > 0) {
            ps.setInt(index, value);
        } else {
            ps.setNull(index, java.sql.Types.INTEGER);
        }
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

    private BigDecimal parseDecimal(String value) {
        try {
            return new BigDecimal(value.trim());
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }
}
