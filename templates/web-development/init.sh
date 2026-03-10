#!/bin/bash

# ============================================================
# Web 开发项目启动脚本
# 用途：启动前端和后端开发服务器
# ============================================================

set -e

echo "=========================================="
echo "  Web 开发环境"
echo "=========================================="

# 配置端口
FRONTEND_PORT=${FRONTEND_PORT:-5173}
BACKEND_PORT=${BACKEND_PORT:-8080}

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

# 检查目录结构
check_structure() {
    echo "[1/4] 检查项目结构..."
    
    if [ ! -d "frontend" ]; then
        echo "警告: frontend/ 目录不存在"
        echo "如需前端项目，请创建 frontend/ 目录"
    else
        echo "  ✓ frontend/ 目录存在"
    fi
    
    if [ ! -d "backend" ]; then
        echo "警告: backend/ 目录不存在"
        echo "如需后端项目，请创建 backend/ 目录"
    else
        echo "  ✓ backend/ 目录存在"
    fi
}

# 安装依赖
install_dependencies() {
    echo "[2/4] 检查并安装依赖..."
    
    # 前端依赖
    if [ -d "frontend" ] && [ -f "frontend/package.json" ]; then
        if [ ! -d "frontend/node_modules" ]; then
            echo "  安装前端依赖..."
            cd frontend && npm install && cd ..
        else
            echo "  ✓ 前端依赖已安装"
        fi
    fi
    
    # 后端依赖
    if [ -d "backend" ]; then
        if [ -f "backend/pom.xml" ]; then
            echo "  ✓ 后端使用 Maven"
        elif [ -f "backend/package.json" ]; then
            echo "  ✓ 后端使用 Node.js"
        fi
    fi
}

# 启动后端
start_backend() {
    if [ ! -d "backend" ]; then
        echo "[3/4] 跳过后端（目录不存在）"
        return
    fi
    
    echo "[3/4] 启动后端服务 (端口: $BACKEND_PORT)..."
    
    cd backend
    
    if [ -f "./mvnw" ]; then
        ./mvnw spring-boot:run -Dspring-boot.run.arguments="--server.port=$BACKEND_PORT" &
    elif [ -f "pom.xml" ] && command -v mvn &> /dev/null; then
        mvn spring-boot:run -Dspring-boot.run.arguments="--server.port=$BACKEND_PORT" &
    elif [ -f "package.json" ]; then
        npm run dev &
    else
        echo "  无法确定如何启动后端"
    fi
    
    cd ..
    echo "  ✓ 后端已启动"
}

# 启动前端
start_frontend() {
    if [ ! -d "frontend" ]; then
        echo "[4/4] 跳过前端（目录不存在）"
        return
    fi
    
    echo "[4/4] 启动前端服务 (端口: $FRONTEND_PORT)..."
    
    cd frontend
    
    if grep -q '"dev"' package.json; then
        npm run dev -- --port "$FRONTEND_PORT" &
    elif grep -q '"serve"' package.json; then
        npm run serve -- --port "$FRONTEND_PORT" &
    else
        npm run start -- --port "$FRONTEND_PORT" &
    fi
    
    cd ..
    echo "  ✓ 前端已启动"
}

# 主流程
main() {
    check_structure
    install_dependencies
    start_backend
    
    echo ""
    echo "等待后端启动..."
    sleep 5
    
    start_frontend
    
    echo ""
    echo "=========================================="
    echo "  服务已启动!"
    echo "=========================================="
    
    [ -d "frontend" ] && echo "  前端: http://localhost:$FRONTEND_PORT"
    [ -d "backend" ] && echo "  后端: http://localhost:$BACKEND_PORT"
    
    echo ""
    echo "  按 Ctrl+C 停止所有服务"
    echo "=========================================="
    
    wait
}

# 捕获退出信号
trap 'echo "停止服务..."; kill $(jobs -p) 2>/dev/null; exit 0' INT TERM

main
