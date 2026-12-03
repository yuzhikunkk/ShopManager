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
import com.shop.entity.StockOut;
import com.shop.entity.StockOutItem;
import com.shop.util.DBUtil;

/**
 * 出库管理：销售出库 / 报损出库
 * 销售出库扣减库存并自动生成收入；报损出库只扣减库存，不产生收支。
 */
@WebServlet("/stockOut")
public class StockOutServlet extends HttpServlet {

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
            throw new ServletException("出库单查询失败", e);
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
                throw new ServletException("出库单查询失败", e);
            }
        }
    }

    /** 出库单列表 */
    private void list(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String sql = "SELECT so.id, so.out_no, so.out_type, so.out_time, so.total_amount, so.remark, "
                + "(SELECT COUNT(*) FROM stock_out_item i WHERE i.stock_out_id = so.id) AS item_count "
                + "FROM stock_out so ORDER BY so.id DESC";

        List<StockOut> list = new ArrayList<StockOut>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                StockOut so = new StockOut();
                so.setId(rs.getInt("id"));
                so.setOutNo(rs.getString("out_no"));
                so.setOutType(rs.getString("out_type"));
                so.setOutTime(rs.getTimestamp("out_time"));
                so.setTotalAmount(rs.getBigDecimal("total_amount"));
                so.setRemark(rs.getString("remark"));
                so.setItemCount(rs.getInt("item_count"));
                list.add(so);
            }
        }
        request.setAttribute("stockOutList", list);
        request.getRequestDispatcher("/stockOutList.jsp").forward(request, response);
    }

    /** 跳到新增出库单页面 */
    private void toAdd(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        try (Connection conn = DBUtil.getConnection()) {
            request.setAttribute("goodsList", loadGoods(conn));
        }
        request.getRequestDispatcher("/stockOut.jsp").forward(request, response);
    }

    /** 查看单据明细 */
    private void detail(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        int id = parseInt(request.getParameter("id"), 0);

        String mainSql = "SELECT id, out_no, out_type, out_time, total_amount, remark FROM stock_out WHERE id = ?";
        String itemSql = "SELECT i.id, i.stock_out_id, i.goods_id, i.quantity, i.price, i.amount, "
                + "g.name AS goods_name, g.spec "
                + "FROM stock_out_item i LEFT JOIN goods g ON i.goods_id = g.id "
                + "WHERE i.stock_out_id = ? ORDER BY i.id";

        try (Connection conn = DBUtil.getConnection()) {
            StockOut detail = null;
            try (PreparedStatement ps = conn.prepareStatement(mainSql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        detail = new StockOut();
                        detail.setId(rs.getInt("id"));
                        detail.setOutNo(rs.getString("out_no"));
                        detail.setOutType(rs.getString("out_type"));
                        detail.setOutTime(rs.getTimestamp("out_time"));
                        detail.setTotalAmount(rs.getBigDecimal("total_amount"));
                        detail.setRemark(rs.getString("remark"));
                    }
                }
            }

            List<StockOutItem> items = new ArrayList<StockOutItem>();
            try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        StockOutItem item = new StockOutItem();
                        item.setId(rs.getInt("id"));
                        item.setStockOutId(rs.getInt("stock_out_id"));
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

    /** 保存出库单：校验库存、扣减库存、生成明细；销售出库额外生成收入 */
    private void add(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String outType = trim(request.getParameter("outType"));
        if (!StockOut.TYPE_SALE.equals(outType) && !StockOut.TYPE_LOSS.equals(outType)) {
            outType = StockOut.TYPE_SALE;
        }
        String remark = trim(request.getParameter("remark"));
        String[] goodsIds = request.getParameterValues("goodsId");
        String[] quantities = request.getParameterValues("quantity");
        String[] prices = request.getParameterValues("price");

        List<StockOutItem> items = new ArrayList<StockOutItem>();
        if (goodsIds != null) {
            for (int i = 0; i < goodsIds.length; i++) {
                int goodsId = parseInt(goodsIds[i], 0);
                int quantity = parseInt(valueAt(quantities, i), 0);
                BigDecimal price = parseDecimal(valueAt(prices, i));
                if (goodsId > 0 && quantity > 0) {
                    StockOutItem item = new StockOutItem();
                    item.setGoodsId(goodsId);
                    item.setQuantity(quantity);
                    item.setPrice(price);
                    item.setAmount(price.multiply(new BigDecimal(quantity)));
                    items.add(item);
                }
            }
        }

        if (items.isEmpty()) {
            flash(request, "请至少选择一款商品并填写有效数量");
            response.sendRedirect(request.getContextPath() + "/stockOut?action=toAdd");
            return;
        }

        BigDecimal totalAmount = BigDecimal.ZERO;
        for (StockOutItem item : items) {
            totalAmount = totalAmount.add(item.getAmount());
        }

        String outNo = "CK" + new SimpleDateFormat("yyyyMMddHHmmssSSS").format(new Date());
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // 1. 校验库存并扣减（FOR UPDATE 防止并发超卖）
            String checkSql = "SELECT name, stock FROM goods WHERE id = ? FOR UPDATE";
            String stockSql = "UPDATE goods SET stock = stock - ? WHERE id = ?";
            for (StockOutItem item : items) {
                int stock;
                String goodsName;
                try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                    ps.setInt(1, item.getGoodsId());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalStateException("商品不存在，无法出库");
                        }
                        goodsName = rs.getString("name");
                        stock = rs.getInt("stock");
                    }
                }
                if (stock < item.getQuantity()) {
                    throw new IllegalStateException("商品【" + goodsName + "】库存不足，当前库存 "
                            + stock + "，本次出库 " + item.getQuantity());
                }
                try (PreparedStatement ps = conn.prepareStatement(stockSql)) {
                    ps.setInt(1, item.getQuantity());
                    ps.setInt(2, item.getGoodsId());
                    ps.executeUpdate();
                }
            }

            // 2. 出库主单
            int stockOutId;
            String mainSql = "INSERT INTO stock_out (out_no, out_type, out_time, total_amount, remark) "
                    + "VALUES (?, ?, NOW(), ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(mainSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, outNo);
                ps.setString(2, outType);
                ps.setBigDecimal(3, totalAmount);
                ps.setString(4, remark);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("获取出库单主键失败");
                    }
                    stockOutId = keys.getInt(1);
                }
            }

            // 3. 出库明细
            String itemSql = "INSERT INTO stock_out_item (stock_out_id, goods_id, quantity, price, amount) "
                    + "VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                for (StockOutItem item : items) {
                    ps.setInt(1, stockOutId);
                    ps.setInt(2, item.getGoodsId());
                    ps.setInt(3, item.getQuantity());
                    ps.setBigDecimal(4, item.getPrice());
                    ps.setBigDecimal(5, item.getAmount());
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            // 4. 销售出库自动生成收入（报损出库不产生收支）
            if (StockOut.TYPE_SALE.equals(outType)) {
                String financeSql = "INSERT INTO finance (type, amount, source, biz_type, ref_id, remark, create_time) "
                        + "VALUES ('收入', ?, '自动', '销售出库', ?, ?, NOW())";
                try (PreparedStatement ps = conn.prepareStatement(financeSql)) {
                    ps.setBigDecimal(1, totalAmount);
                    ps.setInt(2, stockOutId);
                    ps.setString(3, "出库单 " + outNo + " 自动生成");
                    ps.executeUpdate();
                }
            }

            conn.commit();
            flash(request, outType + "成功，单号：" + outNo + "，金额：" + totalAmount + " 元");
            response.sendRedirect(request.getContextPath() + "/stockOut?action=list");

        } catch (IllegalStateException e) {
            DBUtil.rollbackQuietly(conn);
            flash(request, e.getMessage());
            response.sendRedirect(request.getContextPath() + "/stockOut?action=toAdd");
        } catch (Exception e) {
            DBUtil.rollbackQuietly(conn);
            throw new ServletException("出库保存失败", e);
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
