@echo off
chcp 65001 > nul
setlocal

set "ROOT=%~dp0"
set "BACKEND_DIR=%ROOT%backend"
set "PLATFORM_DIR=%ROOT%frontend"
set "WEB_DIR=%ROOT%frontend\frontend"
set "CONDA_ENV=detect_model"

echo ========================================
echo   智鉴系统 - 启动脚本
echo ========================================
echo 项目目录: %ROOT%
echo.

if not exist "%BACKEND_DIR%\bridge_service.py" (
    echo [错误] 未找到 backend\bridge_service.py
    pause
    exit /b 1
)

if not exist "%PLATFORM_DIR%\docker-compose-infra.yml" (
    echo [错误] 未找到 frontend\docker-compose-infra.yml
    pause
    exit /b 1
)

echo [1/4] 启动 Docker 基础组件...
docker-compose -f "%PLATFORM_DIR%\docker-compose-infra.yml" up -d
if errorlevel 1 (
    echo [错误] Docker 基础组件启动失败，请确认 Docker Desktop 已启动。
    pause
    exit /b 1
)
echo [完成] Docker 基础组件已启动
echo.

echo [2/4] 启动 AI Bridge，端口 5000...
start "ZhiJian-AI-Bridge" cmd /k "cd /d "%BACKEND_DIR%" && set HF_HUB_OFFLINE=1 && conda run -n %CONDA_ENV% --live-stream python -u bridge_service.py"
echo [完成] AI Bridge 正在加载模型
echo.

echo [3/4] 启动 Java 微服务，端口 9001-9006...
where java > nul 2> nul
if errorlevel 1 (
    echo [错误] 未找到 java 命令，请先安装 JDK 17 并配置 PATH。
    pause
    exit /b 1
)

cd /d "%PLATFORM_DIR%"

if not exist "auth-service\target\auth-service-0.0.1-SNAPSHOT.jar" (
    echo [提示] 未找到微服务 jar 包，请先执行:
    echo        cd frontend
    echo        mvn clean package -DskipTests
    pause
    exit /b 1
)

start "ZhiJian-auth-service" /min java -jar auth-service\target\auth-service-0.0.1-SNAPSHOT.jar
echo   auth-service      9001
start "ZhiJian-video-service" /min java -jar video-service\target\video-service-0.0.1-SNAPSHOT.jar
echo   video-service     9002
start "ZhiJian-worker-service" /min java -jar worker-service\target\worker-service-0.0.1-SNAPSHOT.jar
echo   worker-service    9003
start "ZhiJian-detection-service" /min java -jar detection-service\target\detection-service-0.0.1-SNAPSHOT.jar
echo   detection-service 9004
start "ZhiJian-websocket-service" /min java -jar websocket-service\target\websocket-service-0.0.1-SNAPSHOT.jar
echo   websocket-service 9005
start "ZhiJian-audit-service" /min java -jar audit-service\target\audit-service-0.0.1-SNAPSHOT.jar
echo   audit-service     9006
echo [完成] Java 微服务已启动
echo.

echo [4/4] 启动 React 前端，端口 3000...
if not exist "%WEB_DIR%\package.json" (
    echo [错误] 未找到 frontend\frontend\package.json
    pause
    exit /b 1
)

if not exist "%WEB_DIR%\node_modules" (
    echo [提示] 未找到 node_modules，请先执行:
    echo        cd frontend\frontend
    echo        npm install
    pause
    exit /b 1
)

start "ZhiJian-Frontend" cmd /k "cd /d "%WEB_DIR%" && npx vite --port 3000 --host 127.0.0.1"
echo [完成] 前端正在启动
echo.

echo 等待服务初始化...
ping 127.0.0.1 -n 16 > nul

echo.
echo ========================================
echo   启动命令已执行
echo   访问地址: http://127.0.0.1:3000
echo   默认账号: admin / Admin@123
echo ========================================
echo.

echo 端口检查:
for %%p in (3000 5000 9001 9002 9003 9004 9005 9006) do (
    netstat -ano | findstr "LISTENING" | findstr ":%%p " > nul && (
        echo   %%p: OK
    ) || (
        echo   %%p: WAIT
    )
)

echo.
pause
