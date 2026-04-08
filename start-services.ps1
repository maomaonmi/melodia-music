# 网易云音乐网站启动脚本 - PowerShell版本

Write-Host "启动网易云音乐网站服务..." -ForegroundColor Green
Write-Host ""

# 设置环境变量
$env:API_PORT = 3000
$env:TOMCAT_PORT = 8080

# 启动网易云音乐API服务
Write-Host "正在启动网易云音乐API服务..." -ForegroundColor Yellow
Set-Location "api-enhanced"
$apiProcess = Start-Process -FilePath "node" -ArgumentList "app.js" -PassThru -WindowStyle Minimized
Set-Location ".."

# 等待API服务启动
Write-Host "等待API服务启动..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# 检查API服务是否正常启动
if ($apiProcess.HasExited -eq $false) {
    Write-Host "API服务启动成功！PID: $($apiProcess.Id)" -ForegroundColor Green
} else {
    Write-Host "API服务启动失败！" -ForegroundColor Red
    Read-Host "按Enter键退出"
    exit 1
}

# 启动Tomcat服务
Write-Host "正在启动Tomcat服务..." -ForegroundColor Yellow
$tomcatProcess = Start-Process -FilePath "mvn" -ArgumentList "tomcat7:run" -PassThru -WindowStyle Minimized

# 等待Tomcat启动
Write-Host "等待Tomcat服务启动..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# 检查Tomcat是否正常启动
if ($tomcatProcess.HasExited -eq $false) {
    Write-Host "Tomcat服务启动成功！PID: $($tomcatProcess.Id)" -ForegroundColor Green
} else {
    Write-Host "Tomcat服务启动失败！" -ForegroundColor Red
    Stop-Process -Id $apiProcess.Id -Force
    Read-Host "按Enter键退出"
    exit 1
}

Write-Host ""
Write-Host "所有服务已启动完成！" -ForegroundColor Green
Write-Host "API服务: http://localhost:$env:API_PORT" -ForegroundColor Cyan
Write-Host "Web应用: http://localhost:$env:TOMCAT_PORT" -ForegroundColor Cyan
Write-Host ""

# 设置Ctrl+C处理函数
$host.UI.RawUI.WindowTitle = "网易云音乐网站 - 运行中"

Write-Host "按 Ctrl+C 停止所有服务..." -ForegroundColor Yellow

# 等待用户中断
try {
    do {
        Start-Sleep -Seconds 1
    } while ($true)
} catch {
    # 捕获中断信号
}

# 停止服务
Write-Host ""
Write-Host "正在停止服务..." -ForegroundColor Yellow

if ($apiProcess.HasExited -eq $false) {
    Stop-Process -Id $apiProcess.Id -Force
}

if ($tomcatProcess.HasExited -eq $false) {
    Stop-Process -Id $tomcatProcess.Id -Force
}

Write-Host "服务已停止。" -ForegroundColor Green
Read-Host "按Enter键退出"