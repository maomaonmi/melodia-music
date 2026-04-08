# 多阶段构建的Dockerfile
FROM maven:3.8.8-openjdk-8-slim AS builder

# 设置工作目录
WORKDIR /app

# 复制pom.xml和源代码
COPY pom.xml .
COPY src ./src

# 构建应用
RUN mvn clean package -DskipTests

# 运行时镜像
FROM tomcat:8.5-jre8-slim

# 安装Node.js用于运行API服务
RUN apt-get update && apt-get install -y \
    curl \
    gnupg \
    && curl -sL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 设置工作目录
WORKDIR /usr/local/tomcat

# 复制构建好的war文件
COPY --from=builder /app/target/*.war webapps/ROOT.war

# 复制API服务
COPY api-enhanced /app/api-enhanced

# 安装API服务依赖
WORKDIR /app/api-enhanced
RUN npm install --production

# 创建启动脚本
WORKDIR /usr/local/tomcat
COPY start-services.sh .
RUN chmod +x start-services.sh

# 暴露端口
EXPOSE 8080 3000

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/api/music/health || exit 1

# 启动服务
CMD ["./start-services.sh"]