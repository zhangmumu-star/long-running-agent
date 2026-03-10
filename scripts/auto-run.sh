#!/bin/bash

# ============================================================
# 长时间运行代理框架 - 自动化运行脚本
# 用途：循环调用 opencode，直到所有任务完成
# ============================================================

# 配置
PROJECT_PATH="${1:-.}"
MAX_ITERATIONS=300
DELAY_SECONDS=5
MAX_NO_PROGRESS_ITERATIONS=3

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 全局变量
no_progress_count=0
prev_completed=0

# 获取当前时间戳
get_timestamp() {
    date "+%Y-%m-%d %H:%M:%S"
}

# 带时间戳的打印
log_info() {
    echo -e "${BLUE}[$(get_timestamp)]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[$(get_timestamp)]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[$(get_timestamp)]${NC} $1"
}

log_error() {
    echo -e "${RED}[$(get_timestamp)]${NC} $1"
}

# 打印横幅
print_banner() {
    echo -e "${CYAN}"
    echo "========================================"
    echo "  长时间运行代理框架 - 自动化脚本"
    echo "========================================"
    echo -e "${NC}"
    echo ""
    echo -e "  项目路径:   ${YELLOW}$PROJECT_PATH${NC}"
    echo -e "  最大迭代:   ${YELLOW}$MAX_ITERATIONS${NC}"
    echo -e "  每次延迟:   ${YELLOW}${DELAY_SECONDS}s${NC}"
    echo -e "  无进展限制: ${YELLOW}$MAX_NO_PROGRESS_ITERATIONS${NC}"
    echo ""
}

# 打印完成横幅
print_completion_banner() {
    echo ""
    echo -e "${GREEN}"
    echo "╔════════════════════════════════════════╗"
    echo "║                                        ║"
    echo "║     🎉 所有任务已完成！🎉              ║"
    echo "║                                        ║"
    echo "║     项目开发完成                       ║"
    echo "║                                        ║"
    echo "╚════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
}

# 打印停止横幅
print_stopped_banner() {
    echo ""
    echo -e "${YELLOW}"
    echo "╔════════════════════════════════════════╗"
    echo "║                                        ║"
    echo "║     ⚠️ 脚本已停止 ⚠️                   ║"
    echo "║                                        ║"
    echo "╚════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
}

# 获取统计数据
get_stats() {
    if [ ! -f "core/feature_list.json" ]; then
        echo "0 0"
        return
    fi
    
    local total=$(grep -c '"passes"' core/feature_list.json 2>/dev/null || echo "0")
    local completed=$(grep -c '"passes": true' core/feature_list.json 2>/dev/null || echo "0")
    echo "$total $completed"
}

# 打印统计信息
print_statistics() {
    local stats=$(get_stats)
    local total=$(echo $stats | cut -d' ' -f1)
    local completed=$(echo $stats | cut -d' ' -f2)
    local pending=$((total - completed))
    
    if [ "$total" -gt "0" ]; then
        local percentage=$(awk "BEGIN {printf \"%.1f\", ($completed/$total)*100}")
    else
        local percentage=0
    fi
    
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo -e "${GREEN}  📊 项目进度统计${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo ""
    echo -e "  总功能数：    ${YELLOW}$total${NC}"
    echo -e "  已完成：      ${GREEN}$completed${NC}"
    echo -e "  待完成：      ${RED}$pending${NC}"
    echo -e "  完成率：      ${GREEN}${percentage}%${NC}"
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo ""
}

# 打印下一步提示
print_next_steps() {
    echo -e "${CYAN}========================================${NC}"
    echo -e "${YELLOW}  🚀 下一步操作${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo ""
    echo -e "  1. 查看进度文件："
    echo -e "     ${BLUE}cat core/progress.md${NC}"
    echo ""
    echo -e "  2. 查看 git 历史："
    echo -e "     ${BLUE}git log --oneline -10${NC}"
    echo ""
    echo -e "  3. 继续运行脚本："
    echo -e "     ${BLUE}./scripts/auto-run.sh${NC}"
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo ""
}

# 打印无进展警告
print_no_progress_warning() {
    echo ""
    echo -e "${YELLOW}"
    echo "╔════════════════════════════════════════╗"
    echo "║                                        ║"
    echo "║     ⚠️ 连续无进展警告 ⚠️              ║"
    echo "║                                        ║"
    echo "╚════════════════════════════════════════╝"
    echo -e "${NC}"
    echo ""
    echo -e "${YELLOW}已连续 $no_progress_count 次迭代无进展${NC}"
    echo ""
    echo -e "${YELLOW}可能原因： ${NC}"
    echo -e "  1. 剩余任务需要人工介入"
    echo -e "  2. 需要先手动验证某些功能"
    echo -e "  3. 环境或依赖问题"
    echo ""
    echo -e "${YELLOW}建议: ${NC}"
    echo -e "  1. 查看 core/progress.md 了解详细进度"
    echo -e "  2. 手动测试并更新 core/feature_list.json"
    echo -e "  3. 解决问题后重新运行脚本"
    echo ""
}

# 清理函数
cleanup() {
    echo ""
    log_warn "脚本正在退出..."
    print_statistics
    print_next_steps
    echo -e "${GREEN}感谢使用！再见！${NC}"
    exit 0
}

# 捕获退出信号
trap cleanup INT TERM

# 主流程
main() {
    print_banner
    
    # 切换到项目目录
    if [ -n "$PROJECT_PATH" ] && [ "$PROJECT_PATH" != "." ]; then
        cd "$PROJECT_PATH" || {
            log_error "无法进入项目目录: $PROJECT_PATH"
            exit 1
        }
    fi
    
    echo -e "${BLUE}当前工作目录: $(pwd)${NC}"
    echo ""
    
    # 检查 core/feature_list.json 是否存在
    if [ ! -f "core/feature_list.json" ]; then
        log_error "core/feature_list.json 不存在"
        echo ""
        echo -e "${YELLOW}请先运行 Initializer Agent 初始化项目：${NC}"
        echo ""
        echo -e "  ${BLUE}opencode${NC}"
        echo -e "  然后输入：${CYAN}请阅读 prompts/initializer.md 并按照指示工作${NC}"
        echo ""
        exit 1
    fi
    
    # 检查 prompts/worker.md 是否存在
    if [ ! -f "prompts/worker.md" ]; then
        log_error "prompts/worker.md 不存在"
        echo -e "${YELLOW}请确认这是一个完整的框架项目${NC}"
        exit 1
    fi
    
    # Worker 提示词
    WORKER_PROMPT='请阅读 prompts/worker.md 并按照其中的指示继续工作。'
    
    # 获取初始统计
    local initial_stats=$(get_stats)
    local initial_total=$(echo $initial_stats | cut -d' ' -f1)
    local initial_completed=$(echo $initial_stats | cut -d' ' -f2)
    
    log_info "初始状态: $initial_completed/$initial_completed 已完成"
    echo ""
    
    # 循环执行
    local iteration=0
    
    while [ $iteration -lt $MAX_ITERATIONS ]; do
        iteration=$((iteration + 1))
        
        # 获取当前统计
        local current_stats=$(get_stats)
        local total=$(echo $current_stats | cut -d' ' -f1)
        local completed=$(echo $current_stats | cut -d' ' -f2)
        local pending=$((total - completed))
        
        # 检查是否全部完成
        if [ "$pending" -eq 0 ]; then
            print_completion_banner
            print_statistics
            print_next_steps
            exit 0
        fi
        
        # 显示进度
        echo ""
        echo -e "${CYAN}========================================${NC}"
        echo -e "${YELLOW}  第 $iteration/$MAX_ITERATIONS 次迭代${NC}"
        echo -e "${CYAN}========================================${NC}"
        echo ""
        log_info "当前进度: ${GREEN}$completed${NC}/${YELLOW}$total${NC} 完成, 剩余 ${RED}$pending${NC}"
        echo ""
        
        # 运行 opencode
        log_info "启动 opencode..."
        echo ""
        
        # 设置自动运行环境变量（供 worker.md 检测）
        export AUTO_RUN_MODE=true
        export PROTECTED_FILES="core/config.json:core/feature_list.json:prompts/:templates/"
        
        # 直接运行 opencode，不调用其他脚本
        if opencode run "$WORKER_PROMPT"; then
            log_success "本次迭代完成"
        else
            log_warn "opencode 返回非零状态，继续下一次迭代..."
        fi
        
        # 检查进度变化
        local new_stats=$(get_stats)
        local new_completed=$(echo $new_stats | cut -d' ' -f2)
        
        if [ "$new_completed" -gt "$completed" ]; then
            local diff=$((new_completed - completed))
            log_success "本次完成 ${GREEN}$diff${NC} 个功能"
            no_progress_count=0
        else
            no_progress_count=$((no_progress_count + 1))
            log_warn "本次无新功能完成 (连续无进展: $no_progress_count/$MAX_NO_PROGRESS_ITERATIONS)"
            
            # 检查是否连续无进展
            if [ $no_progress_count -ge $MAX_NO_PROGRESS_ITERATIONS ]; then
                print_no_progress_warning
                print_statistics
                print_next_steps
                exit 1
            fi
        fi
        
        prev_completed=$new_completed
        
        # 如果还有待完成任务，等待后继续
        local final_stats=$(get_stats)
        local final_pending=$(($(echo $final_stats | cut -d' ' -f1) - $(echo $final_stats | cut -d' ' -f2)))
        
        if [ "$final_pending" -gt 0 ]; then
            echo ""
            log_info "等待 ${DELAY_SECONDS} 秒后继续..."
            sleep $DELAY_SECONDS
        fi
    done
    
    # 达到最大迭代次数
    echo ""
    log_warn "达到最大迭代次数 $MAX_ITERATIONS"
    print_stopped_banner
    print_statistics
    print_next_steps
    exit 1
}

# 运行主流程
main
