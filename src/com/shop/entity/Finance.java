package com.shop.entity;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 收支流水
 */
public class Finance {

    /** 收入 */
    public static final String TYPE_INCOME = "收入";
    /** 支出 */
    public static final String TYPE_EXPENSE = "支出";

    /** 自动生成 */
    public static final String SOURCE_AUTO = "自动";
    /** 手动录入 */
    public static final String SOURCE_MANUAL = "手动";

    private Integer id;
    private String type;
    private BigDecimal amount;
    private String source;
    private String bizType;
    private Integer refId;
    private String remark;
    private Date createTime;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public String getBizType() {
        return bizType;
    }

    public void setBizType(String bizType) {
        this.bizType = bizType;
    }

    public Integer getRefId() {
        return refId;
    }

    public void setRefId(Integer refId) {
        this.refId = refId;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }
}
