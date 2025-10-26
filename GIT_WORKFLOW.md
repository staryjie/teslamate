# TeslaMate Fork 维护工作流

本文档说明如何在保持自定义功能（高德地图支持）的同时，持续同步官方TeslaMate仓库的更新。

## 📊 分支策略

```
官方仓库 (teslamate-org/teslamate)
    ↓ fork
你的仓库 (your-username/teslamate)
    ├── main (跟踪官方main)
    └── amap-geocoder (你的自定义功能)
            ↑
            定期 rebase 到 main
```

## 🔧 初始设置

### 1. 配置远程仓库

```bash
cd /data/Code/teslamate

# 查看当前远程仓库
git remote -v

# 添加官方仓库为 upstream（如果还没有）
git remote add upstream https://github.com/teslamate-org/teslamate.git

# 验证配置
git remote -v
# 应该看到:
# origin    https://github.com/YOUR_USERNAME/teslamate.git (你的fork)
# upstream  https://github.com/teslamate-org/teslamate.git (官方仓库)
```

### 2. 保护main分支

```bash
# main分支应该始终保持与官方同步，不做自定义修改
git checkout main
git branch --set-upstream-to=origin/main
```

## 🔄 日常维护流程

### 方案A：Rebase工作流（推荐）

**优点：** 
- 保持提交历史干净线性
- 便于追踪你的自定义改动
- 更容易看出哪些是你的提交

**步骤：**

```bash
# 1. 切换到main分支并同步官方更新
git checkout main
git fetch upstream
git merge upstream/main --ff-only
git push origin main

# 2. 切换到feature分支
git checkout amap-geocoder

# 3. Rebase到最新的main（包含官方更新）
git rebase main

# 4. 如果有冲突，解决冲突
# ... 解决冲突 ...
git add .
git rebase --continue

# 5. 推送到你的仓库（需要force push）
git push origin amap-geocoder --force-with-lease
```

### 方案B：Merge工作流

**优点：**
- 更安全，不会改写历史
- 保留完整的合并历史

**步骤：**

```bash
# 1. 同步main分支
git checkout main
git fetch upstream
git merge upstream/main
git push origin main

# 2. 合并到feature分支
git checkout amap-geocoder
git merge main

# 3. 解决冲突（如果有）
# ... 解决冲突 ...
git add .
git commit

# 4. 推送
git push origin amap-geocoder
```

## 🎯 推荐的Rebase工作流详细说明

### 为什么选择Rebase？

你的自定义提交相对独立：
- 新增文件为主（geocoder_amap.ex, geocoder_dual.ex等）
- 修改现有文件较少（locations.ex, runtime.exs）
- 冲突概率低

### 完整操作流程

```bash
#!/bin/bash
# sync-with-upstream.sh - 同步官方更新脚本

set -e

echo "🔄 开始同步官方TeslaMate更新..."

# 1. 保存当前工作（如果有未提交的改动）
if ! git diff-index --quiet HEAD --; then
    echo "⚠️  检测到未提交的改动，先保存..."
    git stash push -m "Auto stash before sync $(date)"
fi

# 2. 切换到main分支
echo "📌 切换到main分支..."
git checkout main

# 3. 获取官方更新
echo "⬇️  获取官方更新..."
git fetch upstream

# 4. 快进合并到main
echo "🔀 更新main分支..."
if git merge upstream/main --ff-only; then
    echo "✅ main分支已更新"
    git push origin main
else
    echo "❌ main分支有分叉，需要手动处理"
    exit 1
fi

# 5. 切换到feature分支
echo "📌 切换到feature分支..."
git checkout amap-geocoder

# 6. Rebase到最新的main
echo "🔄 Rebase feature分支到最新main..."
if git rebase main; then
    echo "✅ Rebase成功！"
    
    # 7. 推送到远程（使用--force-with-lease更安全）
    echo "⬆️  推送到远程仓库..."
    git push origin amap-geocoder --force-with-lease
    
    echo "🎉 同步完成！"
else
    echo "⚠️  Rebase遇到冲突，需要手动解决"
    echo "解决冲突后运行："
    echo "  git add <冲突文件>"
    echo "  git rebase --continue"
    echo "  git push origin amap-geocoder --force-with-lease"
    exit 1
fi

# 8. 恢复之前保存的工作
if git stash list | grep -q "Auto stash before sync"; then
    echo "📦 恢复之前保存的改动..."
    git stash pop
fi

echo "✨ 全部完成！"
```

## 🔧 冲突解决指南

### 可能的冲突点

基于你的改动，最可能冲突的文件：

1. **`lib/teslamate/locations.ex`**
   - 你的改动：添加了GeocoderFactory
   - 冲突概率：⭐⭐⭐ (中等)
   - 解决策略：保持你的改动，确保新功能正常工作

2. **`config/runtime.exs`**
   - 你的改动：添加了geocoder配置
   - 冲突概率：⭐⭐ (较低)
   - 解决策略：保留你的配置块，合并官方新增的配置

3. **`mix.exs`**
   - 你的改动：无
   - 冲突概率：无
   - 解决策略：直接使用官方版本

4. **`grafana/Dockerfile`**
   - 你的改动：添加了entrypoint和配置脚本
   - 冲突概率：⭐⭐⭐ (中等)
   - 解决策略：合并官方改动的同时保留你的脚本相关行

### 冲突解决步骤

```bash
# 当rebase遇到冲突时

# 1. 查看冲突文件
git status

# 2. 编辑冲突文件，保留需要的改动
# 查找 <<<<<<< HEAD 标记

# 3. 测试改动是否正常
mix test  # 或者运行相关测试

# 4. 标记为已解决
git add <冲突文件>

# 5. 继续rebase
git rebase --continue

# 如果多个冲突，重复2-5步骤

# 6. 完成后推送
git push origin amap-geocoder --force-with-lease
```

## 📝 版本标记策略

### 使用Git Tags标记你的版本

```bash
# 在feature分支上创建版本标签
git checkout amap-geocoder

# 创建标签（建议格式: v官方版本-amap修订号）
git tag -a v2.1.2-amap.1 -m "基于TeslaMate v2.1.2，添加高德地图支持"

# 推送标签
git push origin v2.1.2-amap.1

# 当官方更新到v2.2.0后，同步并创建新标签
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0，添加高德地图支持"
```

### 标签命名规范

```
v<官方版本>-amap.<修订号>

例如：
v2.1.2-amap.1  - 基于官方2.1.2，第1次amap功能发布
v2.1.2-amap.2  - 基于官方2.1.2，第2次修订（bug修复）
v2.2.0-amap.1  - 基于官方2.2.0，同步官方更新
```

## 🚀 构建和部署策略

### 使用你的feature分支构建Docker镜像

```dockerfile
# 方式1：直接从feature分支构建
git checkout amap-geocoder
docker build -t your-registry/teslamate:amap-latest .

# 方式2：使用特定版本标签
git checkout v2.1.2-amap.1
docker build -t your-registry/teslamate:v2.1.2-amap.1 .
```

### Docker Compose配置

```yaml
# docker-compose.yml
services:
  teslamate:
    # 使用你自己的镜像
    image: your-registry/teslamate:amap-latest
    # 或者使用本地构建
    # build:
    #   context: .
    #   dockerfile: Dockerfile
    
    environment:
      GEOCODER_PROVIDER: dual
      AMAP_API_KEY: ${AMAP_API_KEY}
  
  grafana:
    # 使用你自己的Grafana镜像（包含地图配置）
    build:
      context: ./grafana
      dockerfile: Dockerfile
    environment:
      GRAFANA_MAP_TILE_PROVIDER: amap
```

## 📅 定期同步检查清单

建议每周或每月执行一次：

- [ ] 检查官方仓库是否有新版本发布
- [ ] 运行同步脚本
- [ ] 解决冲突（如果有）
- [ ] 运行测试验证功能正常
- [ ] 更新CHANGELOG记录改动
- [ ] 创建新的版本标签
- [ ] 重新构建Docker镜像
- [ ] 在测试环境验证
- [ ] 部署到生产环境

## 🔔 自动化监控（可选）

### GitHub Actions监控官方更新

创建 `.github/workflows/check-upstream.yml`:

```yaml
name: Check Upstream Updates

on:
  schedule:
    - cron: '0 0 * * 1'  # 每周一检查
  workflow_dispatch:  # 手动触发

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          fetch-depth: 0
      
      - name: Add upstream
        run: |
          git remote add upstream https://github.com/teslamate-org/teslamate.git
          git fetch upstream
      
      - name: Check for updates
        run: |
          BEHIND=$(git rev-list --count HEAD..upstream/main)
          if [ $BEHIND -gt 0 ]; then
            echo "⚠️ 官方仓库有 $BEHIND 个新提交"
            echo "请运行同步脚本更新"
            exit 1
          else
            echo "✅ 已是最新版本"
          fi
```

## 🎯 最佳实践总结

### ✅ 推荐做法

1. **main分支纯净**: 始终保持与官方同步，不做任何修改
2. **功能分支独立**: 所有自定义功能放在feature分支
3. **定期同步**: 每周或每次官方发布后同步
4. **使用Rebase**: 保持提交历史清晰
5. **版本标签**: 给每个稳定版本打标签
6. **文档完善**: 记录自定义功能和同步过程
7. **测试验证**: 每次同步后运行测试

### ❌ 避免做法

1. **不要在main分支开发**: 会导致无法干净同步
2. **不要直接修改官方文件**: 优先用新文件扩展功能
3. **不要长期不同步**: 积累太多差异会很难合并
4. **不要忽略冲突**: 仔细解决每个冲突
5. **不要跳过测试**: 确保功能正常工作

## 🔄 长期维护建议

### 考虑贡献回官方

你的高德地图功能可能对其他中国用户有价值，考虑：

1. 完善功能和文档
2. 添加充分的测试
3. 提交Pull Request到官方仓库
4. 如果被接受，就不需要维护fork了！

### PR提交建议

```bash
# 创建一个基于官方main的干净分支
git checkout upstream/main
git checkout -b feature/amap-support-for-pr

# Cherry-pick你的提交（去掉测试/临时提交）
git cherry-pick <commit-hash>

# 推送到你的fork
git push origin feature/amap-support-for-pr

# 在GitHub上创建PR
```

## 📚 相关资源

- [Git Rebase vs Merge](https://www.atlassian.com/git/tutorials/merging-vs-rebasing)
- [GitHub Fork同步指南](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/syncing-a-fork)
- [TeslaMate贡献指南](https://github.com/teslamate-org/teslamate/blob/main/CONTRIBUTING)

## 🆘 问题处理

### 如果Rebase搞乱了

```bash
# 查看reflog找回之前的状态
git reflog

# 重置到rebase之前
git reset --hard HEAD@{n}  # n是reflog中的编号

# 重新开始
```

### 如果不确定操作

```bash
# 创建备份分支
git branch amap-geocoder-backup

# 然后进行操作，出问题可以回退
git checkout amap-geocoder-backup
```

---

**记住：** 保持main分支纯净，在feature分支上定期rebase，就能长期维护你的自定义功能！

