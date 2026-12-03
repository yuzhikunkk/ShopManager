package com.shop.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * JDBC 工具类
 * 负责：加载驱动、获取连接、统一释放资源。
 */
public class DBUtil {

    /** 数据库驱动 */
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    /** 数据库连接地址 */
    private static final String URL =
            "jdbc:mysql://localhost:3306/shop_db"
            + "?useUnicode=true&characterEncoding=UTF-8"
            + "&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true";

    /** 数据库账号 */
    private static final String USERNAME = "root";

    /** 数据库密码（课程演示环境默认值，部署时请按本机情况修改，勿使用日常重要密码） */
    private static final String PASSWORD = "12345678";

    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL 驱动加载失败，请确认 WEB-INF/lib 下存在 mysql 驱动：" + e.getMessage());
        }
    }

    private DBUtil() {
    }

    /**
     * 获取数据库连接
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USERNAME, PASSWORD);
    }

    /**
     * 释放查询相关资源
     */
    public static void close(ResultSet rs, Statement st, Connection conn) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException ignored) {
            }
        }
        close(st, conn);
    }

    /**
     * 释放更新相关资源
     */
    public static void close(Statement st, Connection conn) {
        if (st != null) {
            try {
                st.close();
            } catch (SQLException ignored) {
            }
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException ignored) {
            }
        }
    }

    /**
     * 事务回滚（忽略异常，保证 finally 中不抛出）
     */
    public static void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }
}
