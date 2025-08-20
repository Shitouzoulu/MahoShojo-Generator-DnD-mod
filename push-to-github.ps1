Write-Host "正在推送项目到GitHub仓库..." -ForegroundColor Green
Write-Host ""

# 检查是否已初始化Git仓库
if (-not (Test-Path ".git")) {
    Write-Host "初始化Git仓库..." -ForegroundColor Yellow
    git init
    Write-Host ""
}

# 检查是否已添加远程仓库
$remoteExists = git remote -v 2>$null | Select-String "origin"
if (-not $remoteExists) {
    Write-Host "添加远程仓库..." -ForegroundColor Yellow
    git remote add origin "https://github.com/Shitouzoulu/MahoShojo-Generator-DnD-mod.git"
    Write-Host ""
} else {
    Write-Host "远程仓库已存在" -ForegroundColor Cyan
    Write-Host ""
}

# 添加所有文件
Write-Host "添加文件到暂存区..." -ForegroundColor Yellow
git add .
Write-Host ""

# 提交更改
Write-Host "提交更改..." -ForegroundColor Yellow
git commit -m "Update: MahoShojo Generator with DnD mod and token optimization"
Write-Host ""

# 尝试推送到main分支
Write-Host "推送到main分支..." -ForegroundColor Yellow
$pushResult = git push -u origin main 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "推送成功！" -ForegroundColor Green
} else {
    Write-Host "推送到main分支失败，尝试master分支..." -ForegroundColor Yellow
    $pushResult = git push -u origin master 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "推送到master分支成功！" -ForegroundColor Green
    } else {
        Write-Host "推送失败，请检查错误信息" -ForegroundColor Red
        Write-Host ""
        Write-Host "可能需要先拉取远程更改：" -ForegroundColor Yellow
        Write-Host "git pull origin main --allow-unrelated-histories" -ForegroundColor White
        Write-Host "或者" -ForegroundColor White
        Write-Host "git pull origin master --allow-unrelated-histories" -ForegroundColor White
    }
}

Write-Host ""
Read-Host "按任意键继续"
