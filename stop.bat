@echo off
chcp 65001 > nul
setlocal

set "ROOT=%~dp0"
set "PLATFORM_DIR=%ROOT%frontend"

echo ========================================
echo   智鉴系统 - 停止脚本
echo ========================================
echo.

echo [1/3] 关闭服务窗口...
for %%t in (
    "ZhiJian-AI-Bridge"
    "ZhiJian-auth-service"
    "ZhiJian-video-service"
    "ZhiJian-worker-service"
    "ZhiJian-detection-service"
    "ZhiJian-websocket-service"
    "ZhiJian-audit-service"
    "ZhiJian-Frontend"
) do (
    taskkill /fi "WINDOWTITLE eq %%~t*" /f > nul 2> nul
)
echo [完成] 已尝试关闭服务窗口
echo.

echo [2/3] 清理占用端口的进程...
for %%p in (3000 5000 9001 9002 9003 9004 9005 9006) do (
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr "LISTENING" ^| findstr ":%%p "') do (
        taskkill /f /pid %%a > nul 2> nul
    )
)
echo [完成] 应用进程已停止
echo.

echo [3/3] 停止 Docker 基础组件...
if exist "%PLATFORM_DIR%\docker-compose-infra.yml" (
    docker-compose -f "%PLATFORM_DIR%\docker-compose-infra.yml" down
) else (
    echo [跳过] 未找到 frontend\docker-compose-infra.yml
)

echo.
echo ========================================
echo   系统已停止
echo ========================================
pause
