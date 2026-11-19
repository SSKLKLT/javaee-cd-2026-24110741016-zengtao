# 3A 小游戏社区 —— Tomcat 9 运行镜像（JavaEE8 / javax.servlet）
# 必须用 tomcat:9.x：Tomcat 10+ 是 jakarta.servlet，本项目会 ClassNotFoundException
FROM tomcat:9.0-jdk17-temurin

# 去掉官方镜像自带的示例应用，避免干扰与信息暴露
RUN rm -rf /usr/local/tomcat/webapps/*

# 部署 WAR：文件名决定上下文路径 → 访问 /_3A
COPY target/_3A-1.0-SNAPSHOT.war /usr/local/tomcat/webapps/_3A.war

# 统一编码，避免中文乱码；关闭 JSP 开发模式
ENV CATALINA_OPTS="-Dfile.encoding=UTF-8 -Duser.timezone=Asia/Shanghai"

EXPOSE 8080

# 健康检查：/health 返回 {"status":"UP",...}
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD curl -fsS http://localhost:8080/_3A/health || exit 1

CMD ["catalina.sh", "run"]