# ShopManager 部署文档（从零复现）

本文档面向没有参与开发的人，记录从空环境到可访问系统的完整步骤。全程使用 Java EE 8 / Tomcat 9 / JDK 8 / MySQL 8，不使用 Tomcat 10+ 或 `jakarta.*`。

## 一、环境版本

- JDK 8（验证命令：`java -version`）
- Apache Tomcat 9（验证：启动日志出现 `Server startup in ... ms`）
- MySQL 8（验证命令：`mysql --version`）
- 浏览器：Chrome 或 Edge，用于非 IDE 访问验证

## 二、准备数据库

1. 确认 MySQL 服务已启动，能够使用账号密码登录。
2. 导入仓库中的初始化脚本：

```bash
mysql -u root -p < db/shop_db.sql
```

3. 验证导入结果：

```bash
mysql -u root -p -e "USE shop_db; SHOW TABLES;"
```

应看到 `sys_user`、`goods`、`stock_in`、`finance` 等 9 张表。默认演示账号为 `admin` / `123456`。

## 三、配置数据库连接

编辑 `src/com/shop/util/DBUtil.java`，按本机情况修改以下常量：

- `URL`：`jdbc:mysql://localhost:3306/shop_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true`
- `USERNAME`：本机 MySQL 账号，默认 `root`
- `PASSWORD`：本机 MySQL 密码

修改后重新编译，确保 `WEB-INF/classes/com/shop/util/DBUtil.class` 为最新版本。

## 四、编译与打包

项目为 Eclipse Dynamic Web Project，源码在 `src`，视图在 `webapp`。

1. 编译 Java 源码到 `webapp/WEB-INF/classes`（Eclipse 中自动构建，或手工 `javac -encoding UTF-8 -cp "Tomcat/lib/servlet-api.jar" -d webapp/WEB-INF/classes $(find src -name "*.java")`）。
2. 确认数据库驱动 `mysql-connector-j-8.3.0.jar` 位于 `webapp/WEB-INF/lib`。
3. 进入 `webapp` 目录打包为 WAR：

```bash
cd webapp
jar cf ../ShopManager.war .
```

## 五、部署到 Tomcat 9

方式一（手动部署，推荐用于验证）：把 `ShopManager.war` 复制到 `Tomcat/webapps/`，启动 Tomcat，等待自动解压。

方式二（IDE 部署）：在 Eclipse Servers 视图把项目 Add to Tomcat 并启动。

两种方式差异：手动部署工件固定、贴近生产环境；IDE 部署支持热更新，但依赖本机 IDE 配置。

## 六、非 IDE 访问验证

打开浏览器，依次验证：

1. 未登录访问 `http://localhost:8080/ShopManager/index.jsp`：应被 `LoginFilter` 拦截并跳转到登录页。
2. 访问 `http://localhost:8080/ShopManager/login.jsp`，输入 `admin` / `123456`：应进入系统首页。
3. 进入商品档案新增一条商品：列表页应可见，数据库中可查到新记录。
4. 录入一张采购入库单：库存增加，收支流水出现一条来源为“自动”的支出记录。

## 七、常见故障

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | 驱动未放入 `WEB-INF/lib` | 复制 `mysql-connector-j-8.3.0.jar` 到 `WEB-INF/lib` 后重启 |
| `Communications link failure` | 数据库账号密码或地址不符 | 核对 `DBUtil.java` 连接参数，确认 MySQL 已启动 |
| 中文乱码 | 编码过滤器未生效 | 确认 `EncodingFilter` 在 `web.xml` 中位于 `LoginFilter` 之前 |
| 访问 404 | WAR 名称或上下文路径不符 | 确认访问路径为 `/ShopManager/` |
