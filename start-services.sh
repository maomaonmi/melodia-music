#!/bin/bash

# 启动网易云音乐API服务
echo "Starting Netease Cloud Music API Service..."
cd /app/api-enhanced
PORT=3000 node app.js &
API_PID=$!

# 等待API服务启动
sleep 10

# 检查API服务是否正常启动
if ps -p $API_PID > /dev/null; then
    echo "API Service started successfully with PID: $API_PID"
else
    echo "Failed to start API Service"
    exit 1
fi

# 启动Tomcat服务
echo "Starting Tomcat Server..."
cd /usr/local/tomcat
catalina.sh run &
TOMCAT_PID=$!

# 等待Tomcat启动
sleep 30

# 检查Tomcat是否正常启动
if ps -p $TOMCAT_PID > /dev/null; then
    echo "Tomcat Server started successfully with PID: $TOMCAT_PID"
else
    echo "Failed to start Tomcat Server"
    kill $API_PID 2>/dev/null
    exit 1
fi

# 等待进程结束
echo "All services are running..."
echo "API Service: http://localhost:3000"
echo "Web Application: http://localhost:8080"

# 设置信号处理函数
cleanup() {
    echo "Shutting down services..."
    kill $API_PID 2>/dev/null
    kill $TOMCAT_PID 2>/dev/null
    wait
    echo "Services stopped."
    exit 0
}

trap cleanup SIGTERM SIGINT

# 保持脚本运行
wait