@echo off
chcp 65001 >nul

echo 启动网易云音乐网站服务...
echo.

REM 设置环境变量
set API_PORT=3000
set TOMCAT_PORT=8080

REM 启动网易云音乐API服务
echo 正在启动网易云音乐API服务...
cd api-enhanced
start "Netease API Service" /MIN cmd /c "set PORT=%API_PORT% && node app.js"
cd ..

REM 等待API服务启动
echo 等待API服务启动...
timeout /t 10 /nobreak >nul

REM 检查API服务是否正常启动
tasklist /fi "windowtitle eq Netease API Service" 2>nul | find /i "cmd.exe" >nul
if %errorlevel% equ 0 (
    echo API服务启动成功！
) else (
    echo API服务启动失败！
    pause
    exit /b 1
)

REM 启动Tomcat服务
echo 正在启动Tomcat服务...
start "Tomcat Server" /MIN cmd /c "mvn tomcat7:run"

REM 等待Tomcat启动
echo 等待Tomcat服务启动...
timeout /t 30 /nobreak >nul

REM 检查Tomcat是否正常启动
tasklist /fi "windowtitle eq Tomcat Server" 2>nul | find /i "cmd.exe" >nul
if %errorlevel% equ 0 (
    echo Tomcat服务启动成功！
) else (
    echo Tomcat服务启动失败！
    pause
    exit /b 1
)

echo.
echo 所有服务已启动完成！
echo API服务: http://localhost:%API_PORT%
echo Web应用: http://localhost:%TOMCAT_PORT%
echo.
echo 按任意键停止所有服务...
pause >nul

REM 停止服务
echo 正在停止服务...
taskkill /fi "windowtitle eq Netease API Service" /f >nul 2>&1
taskkill /fi "windowtitle eq Tomcat Server" /f >nul 2>&1

echo 服务已停止。
pause