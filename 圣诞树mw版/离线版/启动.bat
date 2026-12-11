@echo off
chcp 65001 >nul
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo.
  echo 没有找到 Node.js，请先安装 Node.js 后再运行本启动器。
  echo 下载地址： https://nodejs.org/
  echo.
  pause
  exit /b 1
)
node server.mjs
pause