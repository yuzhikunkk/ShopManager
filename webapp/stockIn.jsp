<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.shop.entity.Goods, com.shop.entity.Supplier" %>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
%>
<%
    @SuppressWarnings("unchecked")
    List<Supplier> supplierList = (List<Supplier>) request.getAttribute("supplierList");
    if (supplierList == null) {
        supplierList = new ArrayList<Supplier>();
    }
    @SuppressWarnings("unchecked")
    List<Goods> goodsList = (List<Goods>) request.getAttribute("goodsList");
    if (goodsList == null) {
        goodsList = new ArrayList<Goods>();
    }
    String msg = (String) session.getAttribute("msg");
    if (msg != null) {
        session.removeAttribute("msg");
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>新建采购入库单 - 店铺记账与库存管理系统</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
</head>
<body>
<%@ include file="/WEB-INF/common/nav.jsp" %>

<div class="container">
    <div class="page-title">新建采购入库单 <small>入库后自动增加库存并生成采购支出</small></div>

    <% if (msg != null) { %>
        <div class="alert alert-error"><%= esc(msg) %></div>
    <% } %>

    <% if (supplierList.isEmpty() || goodsList.isEmpty()) { %>
        <div class="alert alert-warn">
            请先维护
            <a href="${pageContext.request.contextPath}/supplier?action=list">供应商</a> 和
            <a href="${pageContext.request.contextPath}/goods?action=list">商品档案</a>，再进行采购入库。
        </div>
    <% } %>

    <form action="${pageContext.request.contextPath}/stockIn" method="post" id="stockInForm" onsubmit="return checkForm();">
        <input type="hidden" name="action" value="add">

        <div class="card">
            <div class="card-title">单据信息</div>
            <div class="form-grid">
                <div class="form-group">
                    <label>供应商 <span class="warn-text">*</span></label>
                    <select name="supplierId" required>
                        <option value="0">-- 请选择供应商 --</option>
                        <% for (Supplier s : supplierList) { %>
                            <option value="<%= s.getId() %>"><%= esc(s.getName()) %></option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label>备注</label>
                    <input type="text" name="remark" maxlength="200" placeholder="选填，如：月初备货">
                </div>
            </div>
        </div>

        <div class="card">
            <div class="card-title">
                <span>入库商品明细</span>
                <button type="button" class="btn btn-sm btn-primary" onclick="addRow()">+ 添加商品</button>
            </div>

            <table class="table" id="itemTable">
                <thead>
                    <tr>
                        <th style="min-width:260px;">商品</th>
                        <th style="width:130px;">数量</th>
                        <th style="width:150px;">入库单价（元）</th>
                        <th style="width:130px;" class="num">小计（元）</th>
                        <th style="width:90px;">操作</th>
                    </tr>
                </thead>
                <tbody id="itemBody">
                </tbody>
            </table>

            <div class="total-line">合计入库金额：<b id="totalAmount">￥0.00</b></div>
        </div>

        <div class="form-actions" style="margin-bottom:30px;">
            <button type="submit" class="btn btn-primary">保存入库单</button>
            <a class="btn" href="${pageContext.request.contextPath}/stockIn?action=list">返回入库单列表</a>
        </div>
    </form>
</div>

<script>
var goodsOptions = '<option value="0">-- 选择商品 --</option>';
<% for (Goods g : goodsList) {
       String label = g.getName()
               + (g.getSpec() == null || g.getSpec().isEmpty() ? "" : "（" + g.getSpec() + "）")
               + " 库存:" + g.getStock();
%>
goodsOptions += '<option value="<%= g.getId() %>" data-price="<%= g.getPurchasePrice() %>"><%= esc(label) %></option>';
<% } %>

function addRow() {
    var tr = document.createElement('tr');
    tr.innerHTML =
        '<td><select name="goodsId" onchange="onGoodsChange(this)">' + goodsOptions + '</select></td>' +
        '<td><input type="number" name="quantity" min="1" value="1" oninput="calcRow(this)"></td>' +
        '<td><input type="number" name="price" step="0.01" min="0" value="0" oninput="calcRow(this)"></td>' +
        '<td class="num subtotal">0.00</td>' +
        '<td><button type="button" class="btn btn-sm btn-danger" onclick="removeRow(this)">删除</button></td>';
    document.getElementById('itemBody').appendChild(tr);
}

function onGoodsChange(select) {
    var option = select.options[select.selectedIndex];
    var price = option.getAttribute('data-price');
    var tr = select.closest('tr');
    if (price !== null && price !== undefined) {
        tr.querySelector('input[name="price"]').value = price;
    }
    calcRow(select);
}

function calcRow(el) {
    var tr = el.closest('tr');
    var qty = parseFloat(tr.querySelector('input[name="quantity"]').value) || 0;
    var price = parseFloat(tr.querySelector('input[name="price"]').value) || 0;
    tr.querySelector('.subtotal').textContent = (qty * price).toFixed(2);
    calcTotal();
}

function calcTotal() {
    var total = 0;
    document.querySelectorAll('#itemBody .subtotal').forEach(function (cell) {
        total += parseFloat(cell.textContent) || 0;
    });
    document.getElementById('totalAmount').textContent = '￥' + total.toFixed(2);
}

function removeRow(btn) {
    btn.closest('tr').remove();
    calcTotal();
}

function checkForm() {
    var rows = document.querySelectorAll('#itemBody tr');
    if (rows.length === 0) {
        alert('请至少添加一款入库商品');
        return false;
    }
    var valid = false;
    rows.forEach(function (tr) {
        var goodsId = tr.querySelector('select[name="goodsId"]').value;
        var qty = parseInt(tr.querySelector('input[name="quantity"]').value, 10) || 0;
        if (goodsId !== '0' && qty > 0) {
            valid = true;
        }
    });
    if (!valid) {
        alert('请选择商品并填写大于 0 的数量');
        return false;
    }
    return true;
}

// 页面加载默认添加一行
addRow();
</script>
<%@ include file="/WEB-INF/common/footer.jsp" %>
