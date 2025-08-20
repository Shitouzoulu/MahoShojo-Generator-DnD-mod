@echo off
echo 正在修复远程仓库配置并推送到目标仓库...
echo.

REM 检查是否已初始化Git仓库
if not exist .git (
    echo 初始化Git仓库...
    git init
    echo.
)

REM 显示当前远程仓库配置
echo 当前远程仓库配置：
git remote -v
echo.

REM 检查是否已添加远程仓库
git remote -v | findstr "origin" >nul
if %errorlevel% equ 0 (
    echo 发现已存在的origin远程仓库，正在更新地址...
    git remote set-url origin https://github.com/Shitouzoulu/MahoShojo-Generator-DnD-mod.git
    echo 远程仓库地址已更新！
) else (
    echo 添加新的远程仓库...
    git remote add origin https://github.com/Shitouzoulu/MahoShojo-Generator-DnD-mod.git
)

echo.
echo 更新后的远程仓库配置：
git remote -v
echo.

REM 添加所有文件
echo 添加文件到暂存区...
git add .
echo.

REM 提交更改
echo 提交更改...
git commit -m "Update: MahoShojo Generator with DnD mod and token optimization"
echo.

REM 尝试推送到main分支
echo 推送到main分支...
git push -u origin main
if %errorlevel% equ 0 (
    echo 推送成功！
) else (
    echo 推送到main分支失败，尝试master分支...
    git push -u origin master
    if %errorlevel% equ 0 (
        echo 推送到master分支成功！
    ) else (
        echo 推送失败，请检查错误信息
        echo.
        echo 可能需要先拉取远程更改：
        echo git pull origin main --allow-unrelated-histories
        echo 或者
        echo git pull origin master --allow-unrelated-histories
    )
)

echo.
pause
