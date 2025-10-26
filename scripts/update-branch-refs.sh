#!/bin/bash

# 批量更新分支引用：amap-geocoder -> amap-geocoder

set -e

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

echo "╔════════════════════════════════════════════════════════╗"
echo "║              更新分支引用                              ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

log_info "查找包含 amap-geocoder 的文件..."

# 查找所有相关文件
FILES=$(find . -type f \( -name "*.md" -o -name "*.sh" \) -not -path "./.git/*" -exec grep -l "amap-geocoder" {} \;)

if [ -z "$FILES" ]; then
    log_success "没有需要更新的文件"
    exit 0
fi

echo ""
log_info "将更新以下文件:"
echo "$FILES"
echo ""

read -p "是否继续？(y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "已取消"
    exit 0
fi

echo ""

# 更新每个文件
COUNT=0
for file in $FILES; do
    log_info "更新 $file..."
    
    # macOS 和 Linux sed 语法兼容
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' 's/feature\/amap-geocoder/amap-geocoder/g' "$file"
    else
        sed -i 's/feature\/amap-geocoder/amap-geocoder/g' "$file"
    fi
    
    log_success "✓ $file"
    ((COUNT++))
done

echo ""
log_success "已更新 $COUNT 个文件"

# 显示git diff
echo ""
log_info "查看更改："
echo ""
git diff --stat

echo ""
read -p "是否查看详细差异？(y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    git diff
fi

echo ""
log_info "下一步操作："
echo "  git add -u"
echo "  git commit -m 'docs: 更新分支引用 amap-geocoder -> amap-geocoder'"
echo ""

