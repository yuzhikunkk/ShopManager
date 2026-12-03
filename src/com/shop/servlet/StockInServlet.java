package com.shop.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.shop.entity.Goods;
import com.shop.entity.StockIn;
import com.shop.entity.StockInItem;
import com.shop.entity.Supplier;
import com.shop.util.DBUtil;

/**
 * 采购入库：新增入库单（主单 + 明细 + 增加库存 + 自动生成支出）、列表、明细
 */
@WebServlet("/stockIn")
public class StockInServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "list";
        }
        try {
            if ("toAdd".equals(action)) {
                toAdd(request, response);
            } else if ("detail".equals(action)) {
                detail(request, response);
            } else {
                list(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("入库单查询失败", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("add".equals(request.getParameter("action"))) {
            add(request, response);
        } else {
            try {
                list(request, response);
            } catch (SQLException e) {
                throw new ServletException("入库单查询失败", e);
            }
        }
    }

    /** 入库单列表 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String sql = "SELECT si.id, si.in_no, si.supplier_id, si.in_time, si.total_amount, si.remark, "
                + "s.name AS supplier_name, "
                + "(SELECT COUNT(*) FROM stock_in_item i WHERE i.stock_in_id = si.id) AS item_count "
                + "FROM stock_in si LEFT JOIN supplier s ON si.supplier_id = s.id "
                + "ORDER BY si.id DESC";

        List<StockIn> list = new ArrayList<StockIn>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StockIn si = new StockIn();
                si.setId(rs.getInt("id"));
                si.setInNo(rs.getString("in_no"));
                si.setSupplierId((Integer) rs.getObject("supplier_id"));
                si.setSupplierName(rs.getString("supplier_name"));
                si.setInTime(rs.getTimestamp("in_time"));
                si.setTotalAmount(rs.getBigDecimal("total_amount"));
                si.setRemark(rs.getString("remark"));
                si.setItemCount(rs.getInt("item_count"));
                list.add(si);
            }
        }
        request.setAttribute("stockInList", list);
        request.getRequestDispatcher("/stockInList.jsp").forward(request, response);
    }

    /** 跳到新增入库单页面，加载供应商和商品下拉数据 */
    private void toAdd(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        try (Connection conn = DBUtil.getConnection()) {
            request.setAttribute("supplierList", loadSuppliers(conn));
            request.setAttribute("goodsList", loadGoods(conn));
        }
        request.getRequestDispatcher("/stockIn.jsp").forward(request, response);
    }

    /** 查看单据明细 */
    private void detail(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        String mainSql = "SELECT si.id, si.in_no, si.supplier_id, si.in_time, si.total_amount, si.remark, "
                + "s.name AS supplier_name "
                + "FROM stock_in si LEFT JOIN supplier s ON si.supplier_id = s.id WHERE si.id = ?";
        String itemSql = "SELECT i.id, i.stock_in_id, i.goods_id, i.quantity, i.price, i.amount, "
                + "g.name AS goods_name, g.spec "
                + "FROM stock_in_item i LEFT JOIN goods g ON i.goods_id = g.id "
                + "WHERE i.stock_in_id = ? ORDER BY i.id";

        try (Connection conn = DBUtil.getConnection()) {
            StockIn detail = null;
            try (PreparedStatement ps = conn.prepareStatement(mainSql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        detail = new StockIn();
                        detail.setId(rs.getInt("id"));
                        detail.setInNo(rs.getString("in_no"));
                        detail.setSupplierId((Integer) rs.getObject("supplier_id"));
                        detail.setSupplierName(rs.getString("supplier_name"));
                        detail.setInTime(rs.getTimestamp("in_time"));
                        detail.setTotalAmount(rs.getBigDecimal("total_amount"));
                        detail.setRemark(rs.getString("remark"));
                    }
                }
            }

            List<StockInItem> items = new ArrayList<StockInItem>();
            try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        StockInItem item = new StockInItem();
                        item.setId(rs.getInt("id"));
                        item.setStockInId(rs.getInt("stock_in_id"));
                        item.setGoodsId(rs.getInt("goods_id"));
                        item.setQuantity(rs.getInt("quantity"));
                        item.setPrice(rs.getBigDecimal("price"));
                        item.setAmount(rs.getBigDecimal("amount"));
                        item.setGoodsName(rs.getString("goods_name"));
                        item.setSpec(rs.getString("spec"));
                        items.add(item);
                    }
                }
            }

            request.setAttribute("detail", detail);
            request.setAttribute("detailItems", items);
            list(request, response);
        }
    }

    /** 保存入库单：主单 + 明细 + 库存增加 + 自动生成采购支出，整体在一个事务中完成 */
    private void add(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int supplierId = parseInt(request.getParameter("supplierId"), 0);
        String remark = trim(request.getParameter("remark"));
        String[] goodsIds = request.getParameterValues("goodsId");
        String[] quantities = request.getParameterValues("quantity");
        String[] prices = request.getParameterValues("price");

        List<StockInItem> items = new ArrayList<StockInItem>();
        if (goodsIds != null) {
            for (int i = 0; i < goodsIds.length; i++) {
                int goodsId = parseInt(goodsIds[i], 0);
                int quantity = parseInt(valueAt(quantities, i), 0);
                BigDecimal price = parseDecimal(valueAt(prices, i));
                if (goodsId > 0 && quantity > 0) {
                    StockInItem item = new StockInItem();
                    item.setGoodsId(goodsId);
                    item.setQuantity(quantity);
                    item.setPrice(price);
                    item.setAmount(price.multiply(new BigDecimal(quantity)));
                    items.add(item);
                }
            }
        }

        if (supplierId <= 0) {
            flash(request, "请选择供应商");
            response.sendRedirect(request.getContextPath() + "/stockIn?action=toAdd");
            return;
        }
        if (items.isEmpty()) {
            flash(request, "请至少选择一款商品并填写有效数量");
            response.sendRedirect(request.getContextPath() + "/stockIn?action=toAdd");
            return;
        }

        BigDecimal totalAmount = BigDecimal.ZERO;
        for (StockInItem item : items) {
            totalAmount = totalAmount.add(item.getAmount());
        }

        String inNo = "RK" + new SimpleDateFormat("yyyyMMddHHmmssSSS").format(new Date());
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 入库主单
            int stockInId;
            String mainSql = "INSERT INTO stock_in (in_no, supplier_id, in_time, total_amount, remark) "
                    + "VALUES (?, ?, NOW(), ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(mainSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, inNo);
                ps.setInt(2, supplierId);
                ps.setBigDecimal(3, totalAmount);
                ps.setString(4, remark);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("获取入库单主键失败");
                    }
                    stockInId = keys.getInt(1);
                }
            }

            // 2. 入库明细 + 商品库存增加
            String itemSql = "INSERT INTO stock_in_item (stock_in_id, goods_id, quantity, price, amount) "
                    + "VALUES (?, ?, ?, ?, ?)";
            String stockSql = "UPDATE goods SET stock = stock + ? WHERE id = ?";
            try (PreparedStatement itemPs = conn.prepareStatement(itemSql);
                 PreparedStatement stockPs = conn.prepareStatement(stockSql)) {
                for (StockInItem item : items) {
                    itemPs.setInt(1, stockInId);
                    itemPs.setInt(2, item.getGoodsId());
                    itemPs.setInt(3, item.getQuantity());
                    itemPs.setBigDecimal(4, item.getPrice());
                    itemPs.setBigDecimal(5, item.getAmount());
                    itemPs.addBatch();

                    stockPs.setInt(1, item.getQuantity());
                    stockPs.setInt(2, item.getGoodsId());
                    stockPs.addBatch();
                }
                itemPs.executeBatch();
                stockPs.executeBatch();
            }

            // 3. 自动生成采购支出
            String financeSql = "INSERT INTO finance (type, amount, source, biz_type, ref_id, remark, create_time) "
                    + "VALUES ('支出', ?, '自动', '采购入库', ?, ?, NOW())";
            try (PreparedStatement ps = conn.prepareStatement(financeSql)) {
                ps.setBigDecimal(1, totalAmount);
                ps.setInt(2, stockInId);
                ps.setString(3, "入库单 " + inNo + " 自动生成");
                ps.executeUpdate();
            }

            conn.commit();
            flash(request, "入库成功，单号：" + inNo + "，金额：" + totalAmount + " 元");
            response.sendRedirect(request.getContextPath() + "/stockIn?action=list");

        } catch (Exception e) {
            DBUtil.rollbackQuietly(conn);
            throw new ServletException("入库保存失败", e);
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignored) {
                }
                try {
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    private List<Supplier> loadSuppliers(Connection conn) throws SQLException {
        List<Supplier> list = new ArrayList<Supplier>();
        String sql = "SELECT id, name FROM supplier ORDER BY id";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Supplier s = new Supplier();
                s.setId(rs.getInt("id"));
                s.setName(rs.getString("name"));
                list.add(s);
            }
        }
        return list;
    }

    private List<Goods> loadGoods(Connection conn) throws SQLException {
        List<Goods> list = new ArrayList<Goods>();
        String sql = "SELECT g.id, g.name, g.spec, g.purchase_price, g.sale_price, g.stock "
                + "FROM goods g ORDER BY g.id";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Goods g = new Goods();
                g.setId(rs.getInt("id"));
                g.setName(rs.getString("name"));
                g.setSpec(rs.getString("spec"));
                g.setPurchasePrice(rs.getBigDecimal("purchase_price"));
                g.setSalePrice(rs.getBigDecimal("sale_price"));
                g.setStock(rs.getInt("stock"));
                list.add(g);
            }
        }
        return list;
    }

    private String valueAt(String[] values, int index) {
        return (values != null && index < values.length) ? values[index] : "";
    }

    private void flash(HttpServletRequest request, String msg) {
        request.getSession().setAttribute("msg", msg);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value.trim());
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
