# 网络连接诊断脚本
# 用于诊断 AI API 连接问题

Write-Host "🔍 网络连接诊断工具" -ForegroundColor Cyan
Write-Host "正在检查网络连接状态..." -ForegroundColor Green
Write-Host ""

# 1. 检查基本网络连通性
Write-Host "1️⃣ 检查基本网络连通性..." -ForegroundColor Yellow

$testUrls = @(
    "https://www.google.com",
    "https://generativelanguage.googleapis.com",
    "https://api.openai.com"
)

foreach ($url in $testUrls) {
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 10 -UseBasicParsing
        Write-Host "✅ $url - 状态码: $($response.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "❌ $url - 错误: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""

# 2. 检查 DNS 解析
Write-Host "2️⃣ 检查 DNS 解析..." -ForegroundColor Yellow

$domains = @(
    "generativelanguage.googleapis.com",
    "api.openai.com"
)

foreach ($domain in $domains) {
    try {
        $ips = Resolve-DnsName -Name $domain -Type A
        Write-Host "✅ $domain 解析到:" -ForegroundColor Green
        foreach ($ip in $ips) {
            Write-Host "   $($ip.IPAddress)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "❌ $domain DNS 解析失败: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""

# 3. 检查代理设置
Write-Host "3️⃣ 检查系统代理设置..." -ForegroundColor Yellow

$proxySettings = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings" -ErrorAction SilentlyContinue

if ($proxySettings.ProxyEnable -eq 1) {
    Write-Host "⚠️  检测到系统代理设置:" -ForegroundColor Yellow
    Write-Host "   代理服务器: $($proxySettings.ProxyServer)" -ForegroundColor Gray
    Write-Host "   自动配置脚本: $($proxySettings.AutoConfigURL)" -ForegroundColor Gray
} else {
    Write-Host "✅ 未检测到系统代理设置" -ForegroundColor Green
}

Write-Host ""

# 4. 检查环境变量中的代理设置
Write-Host "4️⃣ 检查环境变量代理设置..." -ForegroundColor Yellow

$proxyEnvVars = @("HTTP_PROXY", "HTTPS_PROXY", "NO_PROXY", "http_proxy", "https_proxy", "no_proxy")

foreach ($var in $proxyEnvVars) {
    $value = [Environment]::GetEnvironmentVariable($var)
    if ($value) {
        Write-Host "⚠️  环境变量 $var = $value" -ForegroundColor Yellow
    }
}

if (-not ($proxyEnvVars | ForEach-Object { [Environment]::GetEnvironmentVariable($_) } | Where-Object { $_ })) {
    Write-Host "✅ 未检测到环境变量代理设置" -ForegroundColor Green
}

Write-Host ""

# 5. 检查 Node.js 网络配置
Write-Host "5️⃣ 检查 Node.js 网络配置..." -ForegroundColor Yellow

try {
    $nodeVersion = node --version
    Write-Host "✅ Node.js 版本: $nodeVersion" -ForegroundColor Green
    
    # 测试 Node.js 是否能访问网络
    $testScript = @"
const https = require('https');
const options = {
    hostname: 'generativelanguage.googleapis.com',
    port: 443,
    path: '/',
    method: 'GET',
    timeout: 10000
};

const req = https.request(options, (res) => {
    console.log('✅ Node.js 网络访问正常 - 状态码:', res.statusCode);
    process.exit(0);
});

req.on('error', (err) => {
    console.log('❌ Node.js 网络访问失败:', err.message);
    process.exit(1);
});

req.on('timeout', () => {
    console.log('❌ Node.js 网络访问超时');
    req.destroy();
    process.exit(1);
});

req.end();
"@

    $testScript | Out-File -FilePath "temp-test.js" -Encoding UTF8
    Write-Host "正在测试 Node.js 网络访问..." -ForegroundColor Cyan
    node temp-test.js
    Remove-Item "temp-test.js" -ErrorAction SilentlyContinue
    
} catch {
    Write-Host "❌ Node.js 测试失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""

# 6. 提供解决方案建议
Write-Host "6️⃣ 解决方案建议..." -ForegroundColor Cyan

Write-Host "如果检测到网络问题，请尝试以下解决方案:" -ForegroundColor Yellow
Write-Host ""
Write-Host "🔧 方案1: 配置 Node.js 代理" -ForegroundColor Green
Write-Host "   在项目根目录创建 .npmrc 文件:" -ForegroundColor Gray
Write-Host "   proxy=http://your-proxy-server:port" -ForegroundColor Gray
Write-Host "   https-proxy=http://your-proxy-server:port" -ForegroundColor Gray
Write-Host ""
Write-Host "🔧 方案2: 设置环境变量" -ForegroundColor Green
Write-Host "   set HTTP_PROXY=http://your-proxy-server:port" -ForegroundColor Gray
Write-Host "   set HTTPS_PROXY=http://your-proxy-server:port" -ForegroundColor Gray
Write-Host ""
Write-Host "🔧 方案3: 使用系统代理" -ForegroundColor Green
Write-Host "   确保系统代理设置正确，并重启 Node.js 进程" -ForegroundColor Gray
Write-Host ""
Write-Host "🔧 方案4: 检查防火墙" -ForegroundColor Green
Write-Host "   确保防火墙允许 Node.js 访问网络" -ForegroundColor Gray

Write-Host ""
Write-Host "诊断完成！" -ForegroundColor Green
Read-Host "按任意键退出"
