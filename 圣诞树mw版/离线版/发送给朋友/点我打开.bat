@echo off
chcp 65001 >nul
title 星河圣诞树 · 关闭此窗口就停止预览
cd /d "%~dp0"

echo.
echo   正在启动本地预览，稍等一秒会自动打开浏览器…
echo   页面地址： http://127.0.0.1:8123/
echo.
echo   全程不联网。看完直接关掉这个黑窗口就行。
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
pause