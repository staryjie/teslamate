#!/bin/bash

# 验证分支策略更新是否完成

set -e

# 颜色输出
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

echo "╔════════════════════════════════════════════════════════╗"
echo "║          验证分支策略更新                              ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

# 检查1: 新文档是否存在
echo "━━━ 检查新文档 ━━━"
NEW_DOCS=(
    "BRANCH_STRATEGY.md"
    "BRANCH_MIGRATION.md"
    "BRANCH_STRATEGY_UPDATE.md"
)

for doc in "${NEW_DOCS[@]}"; do
    if [ -f "$doc" ]; then
        log_success "$doc 存在"
        ((PASS_COUNT++))
    else
        log_error "$doc 不存在"
        ((FAIL_COUNT++))
    fi
done
echo ""

# 检查2: 脚本是否更新
echo "━━━ 检查脚本更新 ━━━"

if grep -q "STABLE_BRANCH" scripts/sync-upstream.sh; then
    log_success "sync-upstream.sh 已更新为 STABLE_BRANCH"
    ((PASS_COUNT++))
else
    log_error "sync-upstream.sh 未更新"
    ((FAIL_COUNT++))
fi

if grep -q "amap-geocoder" scripts/sync-upstream.sh; then
    log_success "sync-upstream.sh 包含 amap-geocoder 引用"
    ((PASS_COUNT++))
else
    log_error "sync-upstream.sh 不包含 amap-geocoder 引用"
    ((FAIL_COUNT++))
fi
echo ""

# 检查3: 旧引用是否清理
echo "━━━ 检查旧分支引用 ━━━"

OLD_REFS=$(grep -r "feature/amap-geocoder" . \
    --include="*.md" \
    --include="*.sh" \
    --exclude="BRANCH_STRATEGY_UPDATE.md" \
    --exclude="verify-branch-strategy.sh" \
    2>/dev/null || true)

if [ -z "$OLD_REFS" ]; then
    log_success "没有残留的 feature/amap-geocoder 引用"
    ((PASS_COUNT++))
else
    log_warning "发现一些 feature/amap-geocoder 引用（可能是示例）："
    echo "$OLD_REFS" | head -5
    ((WARN_COUNT++))
fi
echo ""

# 检查4: 脚本权限
echo "━━━ 检查脚本权限 ━━━"

SCRIPTS=(
    "scripts/sync-upstream.sh"
    "scripts/push-all.sh"
    "scripts/setup-gitlab.sh"
)

for script in "${SCRIPTS[@]}"; do
    if [ -x "$script" ]; then
        log_success "$script 有执行权限"
        ((PASS_COUNT++))
    else
        log_warning "$script 没有执行权限"
        ((WARN_COUNT++))
    fi
done
echo ""

# 检查5: 关键文件内容
echo "━━━ 检查关键内容 ━━━"

# 检查 BRANCH_STRATEGY.md 是否包含关键章节
if grep -q "amap-geocoder - 长期稳定分支" BRANCH_STRATEGY.md 2>/dev/null; then
    log_success "BRANCH_STRATEGY.md 包含正确的分支说明"
    ((PASS_COUNT++))
else
    log_error "BRANCH_STRATEGY.md 内容可能不正确"
    ((FAIL_COUNT++))
fi

# 检查 scripts/README.md 是否更新
if grep -q "BRANCH_STRATEGY.md" scripts/README.md 2>/dev/null; then
    log_success "scripts/README.md 已添加新文档引用"
    ((PASS_COUNT++))
else
    log_warning "scripts/README.md 可能未更新文档链接"
    ((WARN_COUNT++))
fi
echo ""

# 检查6: Git状态
echo "━━━ 检查Git状态 ━━━"

CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
log_info "当前分支: $CURRENT_BRANCH"

if git rev-parse --verify amap-geocoder >/dev/null 2>&1; then
    log_success "amap-geocoder 分支存在"
    ((PASS_COUNT++))
else
    log_warning "amap-geocoder 分支不存在（可能还未迁移）"
    ((WARN_COUNT++))
fi

if git rev-parse --verify feature/amap-geocoder >/dev/null 2>&1; then
    log_warning "feature/amap-geocoder 分支仍然存在（建议迁移）"
    ((WARN_COUNT++))
else
    log_info "feature/amap-geocoder 分支不存在（已迁移或未使用）"
fi
echo ""

# 检查7: 远程仓库配置
echo "━━━ 检查远程仓库 ━━━"

if git remote | grep -q "^origin$"; then
    log_success "origin 远程仓库已配置"
    ((PASS_COUNT++))
else
    log_warning "origin 远程仓库未配置"
    ((WARN_COUNT++))
fi

if git remote | grep -q "^upstream$"; then
    log_success "upstream 远程仓库已配置"
    ((PASS_COUNT++))
else
    log_warning "upstream 远程仓库未配置"
    ((WARN_COUNT++))
fi

if git remote | grep -q "^gitlab$"; then
    log_success "gitlab 远程仓库已配置"
    ((PASS_COUNT++))
else
    log_info "gitlab 远程仓库未配置（可选）"
fi
echo ""

# 总结
echo "╔════════════════════════════════════════════════════════╗"
echo "║                  验证结果                              ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
log_success "通过: $PASS_COUNT 项"
if [ $WARN_COUNT -gt 0 ]; then
    log_warning "警告: $WARN_COUNT 项"
fi
if [ $FAIL_COUNT -gt 0 ]; then
    log_error "失败: $FAIL_COUNT 项"
fi
echo ""

# 给出建议
if [ $FAIL_COUNT -eq 0 ]; then
    log_success "所有关键检查通过！✨"
    echo ""
    log_info "下一步建议："
    
    if git rev-parse --verify feature/amap-geocoder >/dev/null 2>&1; then
        echo "  1. 迁移分支："
        echo "     bash"
        echo "     git checkout feature/amap-geocoder"
        echo "     git branch -m amap-geocoder"
        echo "     git push origin amap-geocoder"
        echo ""
    fi
    
    echo "  2. 阅读文档："
    echo "     - BRANCH_STRATEGY.md (必读)"
    echo "     - BRANCH_MIGRATION.md (迁移指南)"
    echo ""
    echo "  3. 测试脚本："
    echo "     ./scripts/sync-upstream.sh"
    echo ""
else
    log_error "发现问题，请检查失败项"
    exit 1
fi

exit 0

