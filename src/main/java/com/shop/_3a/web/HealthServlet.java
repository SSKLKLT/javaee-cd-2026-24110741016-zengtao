package com.shop._3a.web;

import com.shop._3a.store.DataStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 部署加固（实验七）：健康检查端点。
 * <p>
 * 供部署后验证脚本与运维探针调用，返回 200 + 一行 JSON，包含运行环境与数据规模，
 * 用于确认“WAR 已解压、应用已启动、内存仓库已初始化”。
 * 不依赖登录，因此不需要走 AuthFilter。
 */
@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    private static final long STARTED_AT = System.currentTimeMillis();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        DataStore store = DataStore.getInstance();
        long uptime = (System.currentTimeMillis() - STARTED_AT) / 1000L;

        String json = "{"
                + "\"status\":\"UP\","
                + "\"app\":\"3A 小游戏社区\","
                + "\"contextPath\":\"" + req.getContextPath() + "\","
                + "\"tomcat\":\"" + getServletContext().getServerInfo() + "\","
                + "\"javaVersion\":\"" + System.getProperty("java.version") + "\","
                + "\"servletApi\":\"" + getServletContext().getMajorVersion() + "."
                + getServletContext().getMinorVersion() + "\","
                + "\"users\":" + store.allUsers().size() + ","
                + "\"posts\":" + store.allPosts().size() + ","
                + "\"uptimeSeconds\":" + uptime + ","
                + "\"checkedAt\":\""
                + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss")) + "\""
                + "}";

        PrintWriter out = resp.getWriter();
        out.write(json);
        out.flush();
    }
}