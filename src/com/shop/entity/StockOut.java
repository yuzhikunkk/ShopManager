package com.shop.entity;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 出库主单（销售出库 / 报损出库）
 */
public class StockOut {

    /** 出库类型常量：销售出库 */
    public static final String TYPE_SALE = "销售出库";
    /** 出库类型常量：报损出库 */
    public static final String TYPE_LOSS = "报损出库";

    private Integer id;
    private String outNo;
    private String outType;
    private Date outTime;
    private BigDecimal totalAmount;
    private String remark;

    /** 商品种数（统计字段） */
    private Integer itemCount;
    /** 明细列表 */
    private List<StockOutItem> items = new ArrayList<StockOutItem>();

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getOutNo() {
        return outNo;
    }

    public void setOutNo(String outNo) {
        this.outNo = outNo;
    }

    public String getOutType() {
        return outType;
    }

    public void setOutType(String outType) {
        this.outType = outType;
    }

    public Date getOutTime() {
        return outTime;
    }

    public void setOutTime(Date outTime) {
        this.outTime = outTime;
    }

    public BigDecimal getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(BigDecimal totalAmount) {
        this.totalAmount = totalAmount;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public Integer getItemCount() {
        return itemCount;
    }

    public void setItemCount(Integer itemCount) {
        this.itemCount = itemCount;
    }

    public List<StockOutItem> getItems() {
        return items;
    }

    public void setItems(List<StockOutItem> items) {
        this.items = items;
    }
}
