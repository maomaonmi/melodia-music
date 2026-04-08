# 切换Claude Code到GLM4.7模型的配置脚本

# 设置环境变量指向智谱GLM4.7模型
$env:ANTHROPIC_BASE_URL = "https://open.bigmodel.cn/api/anthropic"
$env:ANTHROPIC_API_KEY = "your_api_key_here"

# 或者使用另一个网关地址
# $env:ANTHROPIC_BASE_URL = "https://open.bigmodel.cn/api/coding/paas/v4"

Write-Host "已配置Claude Code使用GLM4.7模型"
Write-Host "请确保已在智谱开放平台注册账号并订阅GLM Coding Plan"
Write-Host "然后将your_api_key_here替换为实际的API Key"

# 验证配置
Write-Host "\n当前配置："
Write-Host "ANTHROPIC_BASE_URL: $($env:ANTHROPIC_BASE_URL)"
Write-Host "ANTHROPIC_API_KEY: $($env:ANTHROPIC_API_KEY)"
