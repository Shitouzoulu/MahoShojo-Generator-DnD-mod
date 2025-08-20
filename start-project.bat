@echo off
chcp 65001 >nul
title 魔法少女生成器项目启动器

echo 🚀 正在启动魔法少女生成器项目...
echo.

REM 检查是否在正确的目录
if not exist "package.json" (
    echo ❌ 错误: 请在项目根目录下运行此脚本
    echo 当前目录: %CD%
    echo 请切换到包含 package.json 的目录
    echo.
    pause
    exit /b 1
)

REM 检查 Node.js 是否安装
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ 错误: 未找到 Node.js，请先安装 Node.js
    echo 下载地址: https://nodejs.org/
    echo.
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('node --version') do set NODE_VERSION=%%i
echo ✅ Node.js 版本: %NODE_VERSION%

REM 检查是否已安装依赖
if not exist "node_modules" (
    echo 📦 正在安装项目依赖...
    npm install
    if %errorlevel% neq 0 (
        echo ❌ 依赖安装失败
        pause
        exit /b 1
    )
    echo ✅ 依赖安装完成
)

REM 检查环境配置文件
if not exist ".env.local" (
    echo ⚠️  警告: 未找到 .env.local 文件
    echo 请确保已配置 AI API Key 等环境变量
    echo 参考 env.example 文件进行配置
    echo.
)

echo 🌐 正在启动开发服务器...
echo 服务器启动后会自动打开浏览器
echo 按 Ctrl+C 可以停止服务器
echo.

REM 启动开发服务器并在后台打开浏览器
start "" "http://localhost:3000"
timeout /t 5 /nobreak >nul

npm run dev
