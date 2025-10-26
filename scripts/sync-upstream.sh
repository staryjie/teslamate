#!/bin/bash

# TeslaMate Fork 同步脚本
# 自动同步官方仓库更新到你的feature分支

set -e

# 配置
UPSTREAM_REMOTE="upstream"
UPSTREAM_BRANCH="main"
ORIGIN_REMOTE="origin"
GITLAB_REMOTE="gitlab"  # GitLab远程仓库名称
MAIN_BRANCH="main"
STABLE_BRANCH="amap-geocoder"  # 稳定功能分支（原amap-geocoder）

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# 检查Git仓库
if [ ! -d .git ]; then
    log_error "当前目录不是Git仓库"
    exit 1
fi

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║     TeslaMate Fork 同步工具 - 高德地图版本            ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# 1. 检查upstream远程仓库
log_info "检查远程仓库配置..."
if ! git remote get-url $UPSTREAM_REMOTE >/dev/null 2>&1; then
    log_warning "未找到upstream远程仓库，正在添加..."
    git remote add $UPSTREAM_REMOTE https://github.com/teslamate-org/teslamate.git
    log_success "已添加upstream远程仓库"
fi

# 显示远程仓库信息
echo ""
log_info "远程仓库配置："
git remote -v | grep -E "(origin|upstream|gitlab)" | sed 's/^/    /'

# 检查是否配置了GitLab
HAS_GITLAB=false
if git remote get-url $GITLAB_REMOTE >/dev/null 2>&1; then
    HAS_GITLAB=true
    log_success "检测到GitLab远程仓库"
else
    log_info "未检测到GitLab远程仓库（可选）"
    log_info "如需添加: git remote add gitlab https://gitlab.com/your-username/teslamate.git"
fi
echo ""

# 2. 保存当前工作
CURRENT_BRANCH=$(git branch --show-current)
log_info "当前分支: $CURRENT_BRANCH"

if ! git diff-index --quiet HEAD --; then
    log_warning "检测到未提交的改动，自动保存..."
    STASH_MSG="Auto stash before sync at $(date '+%Y-%m-%d %H:%M:%S')"
    git stash push -m "$STASH_MSG"
    STASHED=true
    log_success "已保存工作区改动"
else
    STASHED=false
    log_success "工作区干净"
fi

# 3. 切换到main分支
echo ""
log_info "切换到 $MAIN_BRANCH 分支..."
git checkout $MAIN_BRANCH

# 4. 获取upstream更新
echo ""
log_info "从官方仓库获取更新..."
git fetch $UPSTREAM_REMOTE

# 检查是否有新提交
COMMITS_BEHIND=$(git rev-list --count HEAD..$UPSTREAM_REMOTE/$UPSTREAM_BRANCH)
log_info "官方仓库领先 $COMMITS_BEHIND 个提交"

if [ "$COMMITS_BEHIND" -eq 0 ]; then
    log_success "已是最新版本，无需同步"
    
    # 切回原分支
    if [ "$CURRENT_BRANCH" != "$MAIN_BRANCH" ]; then
        git checkout $CURRENT_BRANCH
    fi
    
    # 恢复stash
    if [ "$STASHED" = true ]; then
        git stash pop
    fi
    
    exit 0
fi

# 显示新提交
echo ""
log_info "新提交列表："
git log --oneline HEAD..$UPSTREAM_REMOTE/$UPSTREAM_BRANCH | head -10 | sed 's/^/    /'
if [ "$COMMITS_BEHIND" -gt 10 ]; then
    echo "    ... 还有 $((COMMITS_BEHIND - 10)) 个提交"
fi

# 5. 询问是否继续
echo ""
read -p "是否继续同步？(y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_warning "同步已取消"
    git checkout $CURRENT_BRANCH
    if [ "$STASHED" = true ]; then
        git stash pop
    fi
    exit 0
fi

# 6. 快进合并main分支
echo ""
log_info "更新 $MAIN_BRANCH 分支..."
if git merge $UPSTREAM_REMOTE/$UPSTREAM_BRANCH --ff-only; then
    log_success "$MAIN_BRANCH 分支已更新"
    
    # 推送到origin
    log_info "推送到GitHub..."
    if git push $ORIGIN_REMOTE $MAIN_BRANCH; then
        log_success "已推送到 $ORIGIN_REMOTE/$MAIN_BRANCH"
    else
        log_warning "推送失败，可能需要手动推送"
    fi
    
    # 推送到GitLab（如果配置了）
    if [ "$HAS_GITLAB" = true ]; then
        log_info "推送到GitLab..."
        if git push $GITLAB_REMOTE $MAIN_BRANCH; then
            log_success "已推送到 $GITLAB_REMOTE/$MAIN_BRANCH"
        else
            log_warning "GitLab推送失败，可稍后手动推送: git push $GITLAB_REMOTE $MAIN_BRANCH"
        fi
    fi
else
    log_error "$MAIN_BRANCH 分支有本地提交，无法快进合并"
    log_error "请手动处理：git reset --hard $UPSTREAM_REMOTE/$UPSTREAM_BRANCH"
    exit 1
fi

# 7. 切换到稳定分支
echo ""
log_info "切换到 $STABLE_BRANCH 分支..."
if ! git checkout $STABLE_BRANCH; then
    log_error "无法切换到 $STABLE_BRANCH 分支"
    exit 1
fi

# 8. 创建备份分支
BACKUP_BRANCH="${STABLE_BRANCH}-backup-$(date +%Y%m%d-%H%M%S)"
log_info "创建备份分支: $BACKUP_BRANCH"
git branch $BACKUP_BRANCH

# 9. Rebase到最新的main
echo ""
log_info "Rebase $STABLE_BRANCH 到最新的 $MAIN_BRANCH..."
echo ""
log_warning "如果遇到冲突，请按以下步骤处理："
echo "    1. 编辑冲突文件"
echo "    2. git add <冲突文件>"
echo "    3. git rebase --continue"
echo "    4. 重复直到完成"
echo ""
read -p "按回车键继续..." -r

if git rebase $MAIN_BRANCH; then
    log_success "Rebase成功！"
    
    # 10. 推送到远程（使用--force-with-lease更安全）
    echo ""
    log_info "推送到远程仓库..."
    read -p "是否推送到远程？这将使用 --force-with-lease (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # 推送到GitHub
        log_info "推送到GitHub..."
        if git push $ORIGIN_REMOTE $STABLE_BRANCH --force-with-lease; then
            log_success "已推送到 $ORIGIN_REMOTE/$STABLE_BRANCH"
        else
            log_error "GitHub推送失败，远程分支可能被其他人更新"
            log_info "可以使用以下命令强制推送（谨慎）："
            echo "    git push $ORIGIN_REMOTE $STABLE_BRANCH --force"
        fi
        
        # 推送到GitLab（如果配置了）
        if [ "$HAS_GITLAB" = true ]; then
            echo ""
            log_info "推送到GitLab..."
            if git push $GITLAB_REMOTE $STABLE_BRANCH --force-with-lease; then
                log_success "已推送到 $GITLAB_REMOTE/$STABLE_BRANCH"
            else
                log_warning "GitLab推送失败"
                log_info "可稍后手动推送："
                echo "    git push $GITLAB_REMOTE $STABLE_BRANCH --force-with-lease"
            fi
        fi
    else
        log_info "跳过推送，稍后可手动推送："
        echo "    git push $ORIGIN_REMOTE $STABLE_BRANCH --force-with-lease"
        if [ "$HAS_GITLAB" = true ]; then
            echo "    git push $GITLAB_REMOTE $STABLE_BRANCH --force-with-lease"
        fi
    fi
    
    # 清理备份分支
    echo ""
    read -p "同步成功！是否删除备份分支 $BACKUP_BRANCH？(y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git branch -D $BACKUP_BRANCH
        log_success "已删除备份分支"
    else
        log_info "保留备份分支: $BACKUP_BRANCH"
        log_info "确认无问题后可手动删除："
        echo "    git branch -D $BACKUP_BRANCH"
    fi
    
else
    log_error "Rebase遇到冲突或问题"
    echo ""
    log_warning "请按以下步骤处理："
    echo "    1. 查看冲突: git status"
    echo "    2. 编辑冲突文件，解决冲突"
    echo "    3. 标记已解决: git add <文件>"
    echo "    4. 继续rebase: git rebase --continue"
    echo "    5. 如需放弃: git rebase --abort"
    echo ""
    log_info "或恢复到备份分支："
    echo "    git checkout $BACKUP_BRANCH"
    echo "    git branch -D $FEATURE_BRANCH"
    echo "    git checkout -b $FEATURE_BRANCH"
    echo ""
    exit 1
fi

# 11. 恢复stash
if [ "$STASHED" = true ]; then
    echo ""
    log_info "恢复之前保存的工作区改动..."
    if git stash pop; then
        log_success "已恢复工作区改动"
    else
        log_warning "恢复改动时有冲突，请手动处理"
    fi
fi

# 12. 显示总结
echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║                     同步完成！                         ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
log_success "官方更新已同步到 $STABLE_BRANCH 分支"
echo ""
log_info "建议后续操作："
echo "    1. 运行测试: mix test"
echo "    2. 本地验证功能是否正常"
echo "    3. 创建版本标签:"
LATEST_TAG=$(git tag -l "v*-amap.*" | sort -V | tail -1)
if [ -n "$LATEST_TAG" ]; then
    echo "       git tag -a v<新版本>-amap.1 -m '基于TeslaMate <新版本>'"
else
    echo "       git tag -a v2.1.2-amap.1 -m '基于TeslaMate v2.1.2，添加高德地图支持'"
fi
echo "    4. 重新构建Docker镜像"
echo "    5. 在测试环境验证"
echo ""
log_info "如需开发新功能："
echo "    git checkout -b feature/new-feature"
echo "    # 开发并测试"
echo "    git checkout $STABLE_BRANCH"
echo "    git merge feature/new-feature --no-ff"
echo ""

