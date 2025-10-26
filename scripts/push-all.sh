#!/bin/bash

# 推送到所有远程仓库（GitHub + GitLab）

set -e

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 获取当前分支
CURRENT_BRANCH=$(git branch --show-current)

# 解析参数
PUSH_ARGS="$@"
FORCE_FLAG=""

if [[ "$*" == *"--force"* ]] || [[ "$*" == *"-f"* ]]; then
    FORCE_FLAG="--force-with-lease"
    log_info "检测到force标志，将使用 --force-with-lease"
fi

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║              推送到所有远程仓库                         ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

log_info "当前分支: $CURRENT_BRANCH"

# 检测远程仓库
REMOTES=()
if git remote get-url origin >/dev/null 2>&1; then
    REMOTES+=("origin")
fi
if git remote get-url gitlab >/dev/null 2>&1; then
    REMOTES+=("gitlab")
fi

if [ ${#REMOTES[@]} -eq 0 ]; then
    log_error "未找到任何远程仓库"
    exit 1
fi

log_info "目标仓库: ${REMOTES[*]}"

# 如果指定了参数，使用参数；否则推送当前分支
if [ -n "$PUSH_ARGS" ]; then
    PUSH_TARGET="$PUSH_ARGS"
    log_info "推送目标: $PUSH_TARGET"
else
    PUSH_TARGET="$CURRENT_BRANCH"
    log_info "推送目标: 当前分支 ($CURRENT_BRANCH)"
fi

echo ""

# 推送到所有远程仓库
SUCCESS_COUNT=0
FAIL_COUNT=0

for remote in "${REMOTES[@]}"; do
    log_info "推送到 $remote..."
    
    PUSH_CMD="git push $remote $PUSH_TARGET"
    
    # 如果需要force，添加flag
    if [ -n "$FORCE_FLAG" ]; then
        PUSH_CMD="$PUSH_CMD $FORCE_FLAG"
    fi
    
    if eval $PUSH_CMD; then
        log_success "$remote 推送成功"
        ((SUCCESS_COUNT++))
    else
        log_error "$remote 推送失败"
        ((FAIL_COUNT++))
    fi
    echo ""
done

# 总结
echo "╔════════════════════════════════════════════════════════╗"
echo "║                      推送完成                          ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
log_info "成功: $SUCCESS_COUNT 个仓库"
if [ $FAIL_COUNT -gt 0 ]; then
    log_error "失败: $FAIL_COUNT 个仓库"
fi
echo ""

exit $FAIL_COUNT

