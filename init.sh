#!/bin/bash

# ============================================================
# Vue + SpringBoot 项目启动脚本
# 用途：启动前端和后端开发服务器
# ============================================================

set -e

echo "=========================================="
echo "  Vue + SpringBoot 开发环境"
echo "=========================================="

# 配置端口（可通过环境变量覆盖）
FRONTEND_PORT=${FRONTEND_PORT:-5173}
BACKEND_PORT=${BACKEND_PORT:-8080}

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 检查目录结构
check_structure() {
    echo "[1/4] 检查项目结构..."
    
    if [ ! -d "frontend" ]; then
        echo "错误: frontend/ 目录不存在"
        echo "请将 Vue 项目放入 frontend/ 目录"
        exit 1
    fi
    
    if [ ! -d "backend" ]; then
        echo "错误: backend/ 目录不存在"
        echo "请将 SpringBoot 项目放入 backend/ 目录"
        exit 1
    fi
    
    echo "  ✓ frontend/ 目录存在"
    echo "  ✓ backend/ 目录存在"
}

# 安装依赖
install_dependencies() {
    echo "[2/4] 检查并安装依赖..."
    
    # 前端依赖
    if [ -f "frontend/package.json" ]; then
        if [ ! -d "frontend/node_modules" ]; then
            echo "  安装前端依赖..."
            cd frontend && npm install && cd ..
        else
            echo "  ✓ 前端依赖已安装"
        fi
    fi
    
    # 后端依赖 (Maven 会自动处理)
    if [ -f "backend/pom.xml" ]; then
        echo "  ✓ 后端使用 Maven，依赖将在启动时检查"
    fi
}

# 启动后端
start_backend() {
    echo "[3/4] 启动后端服务 (端口: $BACKEND_PORT)..."
    
    cd backend
    
    # 检查是否有 Maven Wrapper
    if [ -f "./mvnw" ]; then
        ./mvnw spring-boot:run -Dspring-boot.run.arguments="--server.port=$BACKEND_PORT" &
    elif command -v mvn &> /dev/null; then
        mvn spring-boot:run -Dspring-boot.run.arguments="--server.port=$BACKEND_PORT" &
    else
        echo "错误: 未找到 Maven，请安装 Maven 或使用 Maven Wrapper"
        exit 1
    fi
    
    BACKEND_PID=$!
    cd ..
    echo "  ✓ 后端已启动 (PID: $BACKEND_PID)"
}

# 启动前端
start_frontend() {
    echo "[4/4] 启动前端服务 (端口: $FRONTEND_PORT)..."
    
    cd frontend
    
    # 检查 package.json 中的 scripts
    if grep -q '"dev"' package.json; then
        npm run dev -- --port "$FRONTEND_PORT" &
    elif grep -q '"serve"' package.json; then
        npm run serve -- --port "$FRONTEND_PORT" &
    else
        npm run start -- --port "$FRONTEND_PORT" &
    fi
    
    FRONTEND_PID=$!
    cd ..
    echo "  ✓ 前端已启动 (PID: $FRONTEND_PID)"
}

# 主流程
main() {
    check_structure
    install_dependencies
    start_backend
    
    # 等待后端启动
    echo ""
    echo "等待后端启动..."
    sleep 8
    
    start_frontend
    
    echo ""
    echo "=========================================="
    echo "  服务已启动!"
    echo "=========================================="
    echo ""
    echo "  前端: http://localhost:$FRONTEND_PORT"
    echo "  后端: http://localhost:$BACKEND_PORT"
    echo ""
    echo "  按 Ctrl+C 停止所有服务"
    echo "=========================================="
    
    # 等待子进程
    wait
}

# 捕获退出信号
trap 'echo "停止服务..."; kill $(jobs -p) 2>/dev/null; exit 0' INT TERM

main
