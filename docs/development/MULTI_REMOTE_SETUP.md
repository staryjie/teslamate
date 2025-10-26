# 多远程仓库管理指南

## 🎯 架构设计

```
官方仓库 (GitHub)
teslamate-org/teslamate
    ↓ fork & 定期同步
    
你的GitHub Fork
your-github/teslamate
    ↓ 镜像同步
    
你的GitLab仓库
your-gitlab/teslamate
```

## 🔧 远程仓库配置

### 当前配置

```bash
# 查看现有远程仓库
git remote -v

# 应该看到：
origin    https://github.com/your-username/teslamate.git
upstream  https://github.com/teslamate-org/teslamate.git
```

### 添加GitLab远程仓库

```bash
# 方式1: 添加为独立remote
git remote add gitlab https://gitlab.com/your-username/teslamate.git

# 方式2: 添加为origin的额外推送URL（推荐）
git remote set-url --add --push origin https://gitlab.com/your-username/teslamate.git
```

## 📊 三种配置方案对比

### 方案A: 独立Remote（灵活性高）⭐ 推荐

```bash
# 配置
git remote add gitlab https://gitlab.com/your-username/teslamate.git

# 特点
- ✅ 可以选择性推送到不同仓库
- ✅ 可以分别配置不同的分支策略
- ✅ 适合需要区分公开/私有仓库的场景
- ⚠️ 需要记住推送到哪个remote

# 使用
git push origin main                    # 推送到GitHub
git push gitlab main                    # 推送到GitLab
git push origin amap-geocoder   # 推送到GitHub
git push gitlab amap-geocoder   # 推送到GitLab
```

### 方案B: 多推送URL（自动同步）

```bash
# 配置
git remote set-url --add --push origin https://github.com/your-username/teslamate.git
git remote set-url --add --push origin https://gitlab.com/your-username/teslamate.git

# 特点
- ✅ 一次推送同步到所有仓库
- ✅ 不会遗漏任何仓库
- ⚠️ 如果一个失败，另一个也不会推送
- ⚠️ 无法选择性推送

# 使用
git push origin main  # 自动推送到GitHub和GitLab
```

### 方案C: All Remote（推送到所有）

```bash
# 配置
git remote add gitlab https://gitlab.com/your-username/teslamate.git
git config --add remote.all.url https://github.com/your-username/teslamate.git
git config --add remote.all.url https://gitlab.com/your-username/teslamate.git

# 使用
git push all main  # 推送到所有配置的仓库
```

## 🚀 推荐配置：方案A（独立Remote）

### 完整配置步骤

```bash
# 1. 查看当前配置
git remote -v

# 2. 添加GitLab
git remote add gitlab https://gitlab.com/your-username/teslamate.git

# 3. 验证配置
git remote -v
# 应该看到：
# origin    https://github.com/your-username/teslamate.git (fetch)
# origin    https://github.com/your-username/teslamate.git (push)
# upstream  https://github.com/teslamate-org/teslamate.git (fetch)
# upstream  https://github.com/teslamate-org/teslamate.git (push)
# gitlab    https://gitlab.com/your-username/teslamate.git (fetch)
# gitlab    https://gitlab.com/your-username/teslamate.git (push)

# 4. 首次推送所有分支到GitLab
git push gitlab --all
git push gitlab --tags

# 5. 设置分支跟踪
git checkout main
git branch --set-upstream-to=origin/main

git checkout amap-geocoder
git branch --set-upstream-to=origin/amap-geocoder
```

## 🔄 日常使用工作流

### 同步官方更新

```bash
# 使用自动脚本（已更新支持GitLab）
./scripts/sync-upstream.sh

# 或手动操作
git checkout main
git fetch upstream
git merge upstream/main --ff-only

# 推送到两个远程仓库
git push origin main
git push gitlab main

# Rebase feature分支
git checkout amap-geocoder
git rebase main

# 推送到两个远程仓库
git push origin amap-geocoder --force-with-lease
git push gitlab amap-geocoder --force-with-lease
```

### 日常开发

```bash
# 在feature分支开发
git checkout amap-geocoder

# 提交改动
git add .
git commit -m "feat: 添加新功能"

# 推送到两个仓库
git push origin amap-geocoder
git push gitlab amap-geocoder
```

### 快捷推送到所有仓库

```bash
# 创建Git别名
git config --global alias.pushall '!git push origin "$@" && git push gitlab "$@" && :'

# 使用
git pushall main
git pushall amap-geocoder
git pushall --tags
```

## 🛠️ 更新同步脚本

同步脚本已更新，支持自动推送到GitLab：

```bash
# 编辑 scripts/sync-upstream.sh，添加GitLab支持
# （见下面的更新版本）

# 使用时会自动推送到两个仓库
./scripts/sync-upstream.sh
```

## 📝 配置文件示例

### .git/config 完整配置

```ini
[remote "origin"]
    url = https://github.com/your-username/teslamate.git
    fetch = +refs/heads/*:refs/remotes/origin/*

[remote "upstream"]
    url = https://github.com/teslamate-org/teslamate.git
    fetch = +refs/heads/*:refs/remotes/upstream/*

[remote "gitlab"]
    url = https://gitlab.com/your-username/teslamate.git
    fetch = +refs/heads/*:refs/remotes/gitlab/*

[branch "main"]
    remote = origin
    merge = refs/heads/main

[branch "amap-geocoder"]
    remote = origin
    merge = refs/heads/amap-geocoder
```

## 🔐 认证配置

### GitHub Token

```bash
# 使用Personal Access Token
git remote set-url origin https://YOUR_TOKEN@github.com/your-username/teslamate.git
```

### GitLab Token

```bash
# 使用Project Access Token
git remote set-url gitlab https://oauth2:YOUR_TOKEN@gitlab.com/your-username/teslamate.git
```

### SSH方式（推荐）

```bash
# GitHub
git remote set-url origin git@github.com:your-username/teslamate.git

# GitLab
git remote set-url gitlab git@gitlab.com:your-username/teslamate.git

# 优点：
# - 更安全
# - 不需要在URL中暴露token
# - 支持多个SSH key
```

## 🎯 使用场景

### 场景1: GitHub作为主仓库，GitLab作为备份

```bash
# 正常推送到GitHub
git push origin main

# 定期同步到GitLab（如每天）
git push gitlab --all
git push gitlab --tags
```

### 场景2: GitLab作为主开发仓库，GitHub作为公开展示

```bash
# 开发时推送到GitLab
git push gitlab amap-geocoder

# 稳定版本推送到GitHub
git checkout main
git push origin main
git push origin --tags
```

### 场景3: 同时保持两个仓库同步

```bash
# 使用pushall别名
git config --global alias.pushall '!f() { git push origin "$@" && git push gitlab "$@"; }; f'

# 每次推送到两个仓库
git pushall main
git pushall amap-geocoder --force-with-lease
```

## 🔍 检查同步状态

```bash
# 查看所有远程分支
git branch -r

# 检查本地与远程的差异
git fetch --all
git log origin/main..HEAD          # 本地领先origin多少
git log HEAD..origin/main          # origin领先本地多少
git log gitlab/main..HEAD          # 本地领先gitlab多少
git log HEAD..gitlab/main          # gitlab领先本地多少

# 检查GitLab和GitHub是否同步
git log origin/main..gitlab/main   # GitHub领先GitLab
git log gitlab/main..origin/main   # GitLab领先GitHub
```

## 🔄 仓库同步脚本

创建 `scripts/sync-all-remotes.sh`:

```bash
#!/bin/bash
# 同步所有远程仓库

echo "🔄 同步所有远程仓库..."

# 获取所有remotes（排除upstream）
REMOTES=$(git remote | grep -v upstream)

# 获取当前分支
CURRENT_BRANCH=$(git branch --show-current)

echo "当前分支: $CURRENT_BRANCH"
echo "目标仓库: $REMOTES"
echo ""

# 推送到所有remotes
for remote in $REMOTES; do
    echo "📤 推送到 $remote..."
    if git push $remote $CURRENT_BRANCH; then
        echo "✅ $remote 推送成功"
    else
        echo "❌ $remote 推送失败"
    fi
    echo ""
done

# 推送tags
echo "🏷️  推送标签..."
for remote in $REMOTES; do
    git push $remote --tags
done

echo "✨ 完成！"
```

## 📊 对比总结

| 特性 | GitHub | GitLab | 用途建议 |
|------|--------|--------|---------|
| 可见性 | 公开 | 私有/公开可选 | GitHub公开展示 |
| CI/CD | GitHub Actions | GitLab CI | 根据需要选择 |
| 协作 | Pull Request | Merge Request | 看团队习惯 |
| 速度 | 国际网络 | 可自建 | GitLab国内更快 |
| 费用 | 免费（公开） | 免费额度更多 | - |

## 🎓 最佳实践

### ✅ 推荐做法

1. **GitHub作为官方同步源** - 方便fork和跟踪官方更新
2. **GitLab作为主开发仓库** - 国内访问快，CI/CD丰富
3. **定期同步两个仓库** - 保持数据一致性
4. **使用SSH认证** - 更安全方便
5. **自动化推送** - 使用脚本或Git hooks

### ❌ 避免做法

1. **不要只推送到一个仓库** - 失去备份意义
2. **不要在两边分别开发** - 容易产生分歧
3. **不要忘记推送tags** - 版本管理需要
4. **不要混用不同的分支策略** - 保持一致

## 🔧 高级配置

### Git Hooks自动推送

创建 `.git/hooks/post-commit`:

```bash
#!/bin/bash
# 提交后自动推送到所有远程仓库（可选）

BRANCH=$(git branch --show-current)

# 只对feature分支自动推送
if [[ $BRANCH == feature/* ]]; then
    git push origin $BRANCH &
    git push gitlab $BRANCH &
fi
```

### Git配置快捷命令

```bash
# 添加到 ~/.gitconfig
[alias]
    # 推送到所有远程
    pushall = !git push origin "$@" && git push gitlab "$@" && :
    
    # 拉取所有远程
    fetchall = !git fetch origin && git fetch gitlab && git fetch upstream
    
    # 查看所有远程状态
    remotes = !git remote -v | column -t
    
    # 同步所有tags
    synctags = !git push origin --tags && git push gitlab --tags
```

## 📱 移动端提醒

可以设置GitLab CI在推送成功后发送通知：

```yaml
# .gitlab-ci.yml
notify:
  stage: notify
  script:
    - echo "代码已同步到GitLab"
    # 可以添加邮件、Slack等通知
  only:
    - main
    - amap-geocoder
```

---

**核心理念：GitHub跟踪官方，GitLab主开发，双仓库互为备份！** 🚀

