@echo off
chcp 65001 >nul
echo ========================================
echo   Melodia 音悦界 - 发布到 GitHub
echo ========================================
echo.

REM 检查 Git 是否安装
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Git，请先安装 Git
    echo 下载地址：https://git-scm.com/
    pause
    exit /b 1
)

echo [1/6] 初始化 Git 仓库...
git init

echo [2/6] 添加文件...
git add .

echo [3/6] 提交更改...
git commit -m "feat: Melodia 音悦界 - 初始化项目"

echo.
echo [4/6] 请输入你的 GitHub 用户名:
set /p GITHUB_USER=

echo [5/6] 关联远程仓库...
git remote add origin https://github.com/%GITHUB_USER%/melodia-music.git

echo [6/6] 推送到 GitHub...
git branch -M main
git push -u origin main

echo.
echo ========================================
echo   ✅ 发布完成！
echo   访问：https://github.com/%GITHUB_USER%/melodia-music
echo ========================================
pause
