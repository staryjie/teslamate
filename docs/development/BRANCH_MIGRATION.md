# 分支迁移指南

## 📌 概述

本指南帮助你将现有的 `feature/amap-geocoder` 分支迁移到新的分支策略：
- 长期稳定分支：`amap-geocoder`
- 临时开发分支：`feature/*`

## 🔄 迁移步骤

### 方案1: 本地重命名分支（推荐）

如果你还没有推送到远程，或者可以强制更新远程：

```bash
# 1. 确保在正确的分支上
git checkout feature/amap-geocoder

# 2. 重命名本地分支
git branch -m amap-geocoder

# 3. 删除远程的旧分支
git push origin --delete feature/amap-geocoder
git push gitlab --delete feature/amap-geocoder

# 4. 推送新分支名
git push origin amap-geocoder
git push gitlab amap-geocoder

# 5. 设置上游跟踪
git branch --set-upstream-to=origin/amap-geocoder
```

### 方案2: 创建新分支（更安全）

如果你想保留原分支作为备份：

```bash
# 1. 从feature/amap-geocoder创建新分支
git checkout feature/amap-geocoder
git checkout -b amap-geocoder

# 2. 推送新分支
git push origin amap-geocoder
git push gitlab amap-geocoder

# 3. 设置上游跟踪
git branch --set-upstream-to=origin/amap-geocoder

# 4. (可选) 稍后删除旧分支
# git branch -D feature/amap-geocoder
# git push origin --delete feature/amap-geocoder
# git push gitlab --delete feature/amap-geocoder
```

## 🚀 迁移后验证

### 1. 检查分支状态

```bash
# 查看所有分支
git branch -a

# 应该看到：
#   main
# * amap-geocoder
#   remotes/origin/main
#   remotes/origin/amap-geocoder
#   remotes/gitlab/main
#   remotes/gitlab/amap-geocoder
```

### 2. 验证远程跟踪

```bash
# 查看分支跟踪信息
git branch -vv

# amap-geocoder应该跟踪 origin/amap-geocoder
```

### 3. 测试推送

```bash
# 测试推送到所有远程
./scripts/push-all.sh
```

## 📋 迁移后的工作流

### 日常开发：创建feature分支

```bash
# 1. 从amap-geocoder创建新feature
git checkout amap-geocoder
git checkout -b feature/add-new-provider

# 2. 开发功能
# ... 编码 ...

# 3. 提交更改
git add .
git commit -m "feat: 添加新的地图服务提供商"

# 4. (可选) 推送feature分支到远程备份
git push origin feature/add-new-provider
```

### 合并feature到稳定分支

```bash
# 1. 切换到amap-geocoder
git checkout amap-geocoder

# 2. 合并feature (保留历史)
git merge feature/add-new-provider --no-ff

# 3. 推送到所有远程
./scripts/push-all.sh

# 4. 删除feature分支
git branch -d feature/add-new-provider
git push origin --delete feature/add-new-provider
git push gitlab --delete feature/add-new-provider
```

### 同步官方更新

```bash
# 使用自动化脚本
./scripts/sync-upstream.sh

# 脚本会自动：
# 1. 更新 main 分支
# 2. Rebase amap-geocoder 到最新 main
# 3. 推送到所有远程
```

## 🏷️ 标签管理

### 在稳定分支上打标签

```bash
# 切换到amap-geocoder
git checkout amap-geocoder

# 创建标签 (格式: v<官方版本>-amap.<修订号>)
git tag -a v2.2.0-amap.1 -m "
基于TeslaMate v2.2.0

新增功能:
- 高德地图逆地理编码
- 智能双模式地理编码
- Grafana地图瓦片配置
"

# 推送标签到所有远程
git push origin --tags
git push gitlab --tags

# 或使用脚本
./scripts/push-all.sh --tags
```

## 🛡️ 分支保护规则

### GitHub分支保护 (可选)

1. 进入你的GitHub仓库
2. Settings → Branches → Add rule
3. 保护 `main` 分支：
   - ✅ Require pull request reviews before merging
   - ✅ Require status checks to pass
   - ✅ Require branches to be up to date
4. 保护 `amap-geocoder` 分支（可选）

### 本地Git Hooks (可选)

创建 `.git/hooks/pre-push` 防止意外推送到main：

```bash
#!/bin/bash
protected_branch='main'
current_branch=$(git symbolic-ref HEAD | sed -e 's,.*/\(.*\),\1,')

if [ $current_branch = $protected_branch ]; then
    echo "❌ 不允许直接推送到 main 分支！"
    echo "ℹ️  main 分支应该只从 upstream 同步"
    exit 1
fi
```

```bash
chmod +x .git/hooks/pre-push
```

## 📊 迁移前后对比

### 迁移前

```
你的仓库:
├── main (跟踪官方)
└── feature/amap-geocoder (自定义功能)
    ├── 临时开发
    ├── 稳定代码
    └── 所有功能混在一起
```

### 迁移后

```
你的仓库:
├── main (跟踪官方，纯净镜像)
├── amap-geocoder (长期稳定分支)
│   └── 只包含已测试的稳定功能
└── feature/* (临时开发分支)
    └── 新功能开发，测试通过后合并到amap-geocoder
```

## ✅ 迁移检查清单

- [ ] 本地分支已重命名：`feature/amap-geocoder` → `amap-geocoder`
- [ ] 远程旧分支已删除：`origin/feature/amap-geocoder`, `gitlab/feature/amap-geocoder`
- [ ] 远程新分支已创建：`origin/amap-geocoder`, `gitlab/amap-geocoder`
- [ ] 本地分支已设置上游跟踪
- [ ] 所有文档和脚本已更新引用
- [ ] 测试推送功能正常
- [ ] 理解新的工作流程

## 🆘 常见问题

### Q: 如果我有未推送的本地提交怎么办？

A: 没问题！重命名分支不会丢失任何提交：

```bash
git checkout feature/amap-geocoder
git log  # 查看你的提交
git branch -m amap-geocoder
git log  # 提交仍然在
```

### Q: 如果远程已经有人在使用feature/amap-geocoder怎么办？

A: 需要协调团队一起迁移：

1. 通知团队成员
2. 确保所有更改已推送
3. 一起执行迁移
4. 团队成员更新本地分支：

```bash
# 团队成员本地更新
git fetch --all
git checkout feature/amap-geocoder
git branch -m amap-geocoder
git branch --set-upstream-to=origin/amap-geocoder
```

### Q: 我可以保留feature/amap-geocoder作为备份吗？

A: 可以，但不推荐。建议：

```bash
# 创建一个标签作为备份
git tag backup-feature-amap-geocoder feature/amap-geocoder
git push origin backup-feature-amap-geocoder
git push gitlab backup-feature-amap-geocoder

# 然后删除分支
git branch -D feature/amap-geocoder
```

### Q: 我已经有多个feature分支了怎么办？

A: 完美！新策略正是为此设计的：

```bash
# 查看所有feature分支
git branch | grep feature/

# 保持现有feature分支不变，它们可以逐个合并到amap-geocoder
feature/add-baidu-maps → 合并到 amap-geocoder → 删除
feature/improve-ui → 合并到 amap-geocoder → 删除
```

### Q: sync-upstream.sh脚本会自动适应新分支名吗？

A: 会的！脚本已经更新为使用 `amap-geocoder`。

```bash
# 查看脚本配置
grep STABLE_BRANCH scripts/sync-upstream.sh
# STABLE_BRANCH="amap-geocoder"
```

## 📚 相关文档

- [BRANCH_STRATEGY.md](BRANCH_STRATEGY.md) - 详细分支策略和工作流
- [GIT_WORKFLOW.md](GIT_WORKFLOW.md) - Git工作流完整指南
- [QUICK_SYNC_GUIDE.md](QUICK_SYNC_GUIDE.md) - 快速同步指南
- [scripts/README.md](scripts/README.md) - 自动化脚本说明

## 🎯 下一步

完成迁移后，建议：

1. ✅ 阅读 [BRANCH_STRATEGY.md](BRANCH_STRATEGY.md) 了解新工作流
2. ✅ 运行 `./scripts/sync-upstream.sh` 测试同步流程
3. ✅ 创建一个测试 feature 分支体验新流程
4. ✅ 在 `amap-geocoder` 分支上打一个版本标签

---

**准备好了吗？开始迁移！** 🚀

```bash
# 快速迁移 (3个命令)
git checkout feature/amap-geocoder
git branch -m amap-geocoder
./scripts/push-all.sh
```

