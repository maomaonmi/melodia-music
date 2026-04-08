@echo off
chcp 65001 >nul
echo ========================================
echo    启动 AI 音乐 Onboarding 开发服务器
echo ========================================
echo.

cd /d "%~dp0ai-music-onboarding"

REM 先停止旧的 Vite 进程
echo [准备] 停止旧的 Vite 进程...
taskkill /F /IM node.exe >nul 2>nul
timeout /t 2 /nobreak >nul

echo [1/1] 启动 Vite 开发服务器...
echo.
echo 访问地址:
echo   - Onboarding: http://localhost:5173/onboarding/?uid=17412370851
echo   - 主页：http://localhost:8083/index.jsp?uid=17412370851
echo.
echo 按 Ctrl+C 停止服务器
echo.

start "" "http://localhost:5173/onboarding/?uid=17412370851&reset=1"

npm run dev:integration

pause
