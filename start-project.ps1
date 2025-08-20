# 魔法少女生成器项目启动脚本
# 作者: AI Assistant
# 功能: 启动开发服务器并自动打开浏览器

Write-Host "🚀 正在启动魔法少女生成器项目..." -ForegroundColor Green

# 检查是否在正确的目录
if (-not (Test-Path "package.json")) {
    Write-Host "❌ 错误: 请在项目根目录下运行此脚本" -ForegroundColor Red
    Write-Host "当前目录: $(Get-Location)" -ForegroundColor Yellow
    Write-Host "请切换到包含 package.json 的目录" -ForegroundColor Yellow
    Read-Host "按任意键退出"
    exit 1
}

# 检查 Node.js 是否安装
try {
    $nodeVersion = node --version
    Write-Host "✅ Node.js 版本: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ 错误: 未找到 Node.js，请先安装 Node.js" -ForegroundColor Red
    Write-Host "下载地址: https://nodejs.org/" -ForegroundColor Yellow
    Read-Host "按任意键退出"
    exit 1
}

# 检查是否已安装依赖
if (-not (Test-Path "node_modules")) {
    Write-Host "📦 正在安装项目依赖..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ 依赖安装失败" -ForegroundColor Red
        Read-Host "按任意键退出"
        exit 1
    }
    Write-Host "✅ 依赖安装完成" -ForegroundColor Green
}

# 检查环境配置文件
if (-not (Test-Path ".env.local")) {
    Write-Host "⚠️  警告: 未找到 .env.local 文件" -ForegroundColor Yellow
    Write-Host "请确保已配置 AI API Key 等环境变量" -ForegroundColor Yellow
    Write-Host "参考 env.example 文件进行配置" -ForegroundColor Cyan
    Write-Host ""
}

# 启动开发服务器
Write-Host "🌐 正在启动开发服务器..." -ForegroundColor Green
Write-Host "服务器启动后会自动打开浏览器" -ForegroundColor Cyan
Write-Host "按 Ctrl+C 可以停止服务器" -ForegroundColor Yellow
Write-Host ""

# 等待服务器启动，然后打开浏览器
Start-Job -ScriptBlock {
    Start-Sleep -Seconds 5
    Start-Process "http://localhost:3000"
} | Out-Null

# 启动开发服务器
npm run dev
