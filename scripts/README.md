# 🛠️ TeslaMate 维护脚本

本目录包含用于维护TeslaMate Fork仓库的实用脚本。

## 📋 脚本列表

### 1. sync-upstream.sh ⭐ 主要脚本

**用途：** 同步官方TeslaMate更新到你的feature分支

**功能：**
- ✅ 自动检查并配置upstream
- ✅ 保存当前工作区改动
- ✅ 更新main分支到最新官方版本
- ✅ Rebase feature分支
- ✅ 自动推送到GitHub和GitLab
- ✅ 创建安全备份分支
- ✅ 提供冲突处理指导

**使用方法：**
```bash
./scripts/sync-upstream.sh
```

**推荐频率：** 每月一次或每次官方发布后

---

### 2. setup-gitlab.sh

**用途：** 交互式配置GitLab远程仓库

**功能：**
- 🔧 引导式添加GitLab remote
- 🔐 支持HTTPS和SSH认证
- 🌐 支持自定义GitLab实例
- 📤 可选立即推送所有分支
- ⚡ 可选配置pushall快捷命令

**使用方法：**
```bash
./scripts/setup-gitlab.sh
```

**使用时机：** 首次配置GitLab仓库时

---

### 3. push-all.sh

**用途：** 一键推送到所有远程仓库

**功能：**
- 📤 同时推送到GitHub和GitLab
- 🔄 支持普通推送和force推送
- ✅ 显示每个仓库的推送状态
- 🎯 自动检测当前分支

**使用方法：**
```bash
# 推送当前分支
./scripts/push-all.sh

# 推送指定分支
./scripts/push-all.sh main

# Force推送
./scripts/push-all.sh amap-geocoder --force

# 推送标签
./scripts/push-all.sh --tags
```

---

## 🌳 分支策略

本项目使用以下分支策略（详见 [BRANCH_STRATEGY.md](../BRANCH_STRATEGY.md)）：

- **`main`** - 纯净镜像，跟踪官方仓库
- **`amap-geocoder`** - 长期稳定分支，包含高德地图功能
- **`feature/*`** - 临时开发分支，开发完成后合并删除

如果你正在从旧的 `feature/amap-geocoder` 迁移，请参见 [BRANCH_MIGRATION.md](../BRANCH_MIGRATION.md)。

## 🚀 快速开始

### 首次设置

```bash
cd /data/Code/teslamate

# 1. 添加官方仓库
git remote add upstream https://github.com/teslamate-org/teslamate.git

# 2. 配置GitLab（可选）
./scripts/setup-gitlab.sh

# 3. 给脚本添加执行权限（如果需要）
chmod +x scripts/*.sh
```

### 日常使用

#### 同步官方更新

```bash
# 每月同步官方更新到amap-geocoder分支
./scripts/sync-upstream.sh
```

#### 开发新功能

```bash
# 1. 创建feature分支
git checkout amap-geocoder
git checkout -b feature/new-feature

# 2. 开发并提交
git add .
git commit -m "feat: 添加新功能"

# 3. 合并到stable
git checkout amap-geocoder
git merge feature/new-feature --no-ff

# 4. 推送到所有仓库
./scripts/push-all.sh

# 5. 删除feature分支
git branch -d feature/new-feature
git push origin --delete feature/new-feature
git push gitlab --delete feature/new-feature
```

#### 版本发布

```bash
# 在amap-geocoder分支上打标签
git checkout amap-geocoder
git tag -a v2.2.0-amap.1 -m "基于v2.2.0"
./scripts/push-all.sh --tags
```

## 📚 相关文档

| 文档 | 内容 | 适合人群 |
|------|------|---------|
| [BRANCH_STRATEGY.md](../BRANCH_STRATEGY.md) | 分支策略说明 | 必读 ⭐⭐⭐ |
| [QUICK_SYNC_GUIDE.md](../QUICK_SYNC_GUIDE.md) | 快速参考 | 日常使用 ⭐ |
| [GIT_WORKFLOW.md](../GIT_WORKFLOW.md) | 详细工作流 | 深入理解 |
| [BRANCH_MIGRATION.md](../BRANCH_MIGRATION.md) | 分支迁移指南 | 旧分支用户 |
| [MULTI_REMOTE_SETUP.md](../MULTI_REMOTE_SETUP.md) | 多仓库管理 | GitLab用户 |

## 🔧 配置Git别名（可选）

在 `~/.gitconfig` 中添加：

```ini
[alias]
    # 推送到所有远程
    pushall = !f() { git push origin "$@" && git push gitlab "$@"; }; f
    
    # 获取所有更新
    fetchall = !git fetch origin && git fetch gitlab && git fetch upstream
    
    # 查看远程状态
    remotes = !git remote -v | column -t
    
    # 同步标签
    synctags = !git push origin --tags && git push gitlab --tags
```

使用：
```bash
git pushall main
git fetchall
git remotes
git synctags
```

## 🔍 故障排除

### 脚本没有执行权限

```bash
chmod +x scripts/*.sh
```

### upstream未配置

```bash
git remote add upstream https://github.com/teslamate-org/teslamate.git
```

### GitLab推送失败

检查认证：
```bash
# HTTPS - 使用token
git remote set-url gitlab https://oauth2:YOUR_TOKEN@gitlab.com/user/repo.git

# SSH - 检查key
ssh -T git@gitlab.com
```

### Rebase冲突

```bash
# 查看冲突文件
git status

# 编辑并解决冲突
vim <冲突文件>

# 标记已解决并继续
git add <冲突文件>
git rebase --continue

# 或放弃rebase
git rebase --abort
```

## 💡 最佳实践

1. **定期同步** - 每月运行一次 `sync-upstream.sh`
2. **使用备份** - 脚本会自动创建备份分支
3. **小步提交** - 频繁commit，便于rebase
4. **测试后推送** - 确保功能正常再推送
5. **双仓库备份** - GitHub + GitLab 双保险

## 🆘 获取帮助

1. 查看详细文档：`QUICK_SYNC_GUIDE.md`
2. 检查脚本内注释
3. 运行脚本时仔细阅读提示

## 📝 版本历史

- v1.0 - 初始版本，基础同步功能
- v1.1 - 添加GitLab支持
- v1.2 - 添加push-all脚本
- v1.3 - 完善错误处理和提示

---

**Made with ❤️ for TeslaMate Fork maintainers**

