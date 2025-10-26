#!/bin/bash

# GitLab远程仓库快速设置脚本

set -e

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║          GitLab 远程仓库配置向导                       ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# 检查是否已配置GitLab
if git remote get-url gitlab >/dev/null 2>&1; then
    CURRENT_URL=$(git remote get-url gitlab)
    log_warning "已配置GitLab远程仓库"
    echo "    当前URL: $CURRENT_URL"
    echo ""
    read -p "是否重新配置？(y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "保持现有配置"
        exit 0
    fi
    git remote remove gitlab
fi

# 选择认证方式
echo "请选择认证方式:"
echo "  1) HTTPS (使用token)"
echo "  2) SSH (推荐)"
echo ""
read -p "选择 (1/2): " -n 1 -r AUTH_METHOD
echo ""

# 输入GitLab信息
echo ""
log_info "请输入GitLab仓库信息"
echo ""

read -p "GitLab用户名/组织名: " GITLAB_USER
read -p "GitLab仓库名 (默认: teslamate): " GITLAB_REPO
GITLAB_REPO=${GITLAB_REPO:-teslamate}

# 可选：自定义GitLab实例
echo ""
read -p "使用自定义GitLab实例？(y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    read -p "GitLab域名 (如 gitlab.example.com): " GITLAB_HOST
else
    GITLAB_HOST="gitlab.com"
fi

# 构建URL
if [ "$AUTH_METHOD" = "2" ]; then
    GITLAB_URL="git@${GITLAB_HOST}:${GITLAB_USER}/${GITLAB_REPO}.git"
    log_info "使用SSH方式: $GITLAB_URL"
else
    GITLAB_URL="https://${GITLAB_HOST}/${GITLAB_USER}/${GITLAB_REPO}.git"
    log_info "使用HTTPS方式: $GITLAB_URL"
    echo ""
    log_warning "提示：如需使用token认证，请在推送时输入token作为密码"
    echo "或配置: git remote set-url gitlab https://oauth2:YOUR_TOKEN@${GITLAB_HOST}/${GITLAB_USER}/${GITLAB_REPO}.git"
fi

# 添加远程仓库
echo ""
log_info "添加GitLab远程仓库..."
git remote add gitlab "$GITLAB_URL"
log_success "已添加GitLab远程仓库"

# 验证配置
echo ""
log_info "当前远程仓库配置："
git remote -v | grep -E "(origin|upstream|gitlab)" | sed 's/^/    /'

# 询问是否立即推送
echo ""
read -p "是否立即推送所有分支到GitLab？(y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    log_info "推送所有分支..."
    
    if git push gitlab --all; then
        log_success "分支推送成功"
    else
        log_warning "分支推送失败，请检查权限或手动推送"
    fi
    
    echo ""
    log_info "推送标签..."
    if git push gitlab --tags; then
        log_success "标签推送成功"
    else
        log_warning "标签推送失败"
    fi
fi

# 配置Git别名
echo ""
read -p "是否配置快捷命令 'git pushall'？(y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    git config --global alias.pushall '!f() { git push origin "$@" && git push gitlab "$@"; }; f'
    log_success "已配置 'git pushall' 命令"
    echo ""
    log_info "使用方法:"
    echo "    git pushall main                        # 推送main分支到两个仓库"
    echo "    git pushall amap-geocoder       # 推送feature分支到两个仓库"
    echo "    git pushall --tags                      # 推送标签到两个仓库"
fi

# 完成
echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║                   配置完成！                           ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
log_success "GitLab远程仓库已配置"
echo ""
log_info "后续操作："
echo "    1. 使用同步脚本时会自动推送到GitLab:"
echo "       ./scripts/sync-upstream.sh"
echo ""
echo "    2. 手动推送到GitLab:"
echo "       git push gitlab main"
echo "       git push gitlab amap-geocoder"
echo ""
echo "    3. 同时推送到两个仓库:"
if git config --global --get alias.pushall >/dev/null 2>&1; then
    echo "       git pushall main"
else
    echo "       git push origin main && git push gitlab main"
fi
echo ""
log_info "相关文档: MULTI_REMOTE_SETUP.md"
echo ""

