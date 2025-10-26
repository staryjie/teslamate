# 分支策略说明

## 🌳 分支架构

```
官方仓库 (upstream)
    └── main
         ↓ 定期同步
你的仓库
    ├── main ──────────────→ 跟踪官方，纯净镜像
    │   ↓ rebase
    ├── amap-geocoder ─────→ 长期稳定分支，高德地图功能
    │   ↑ merge
    └── feature/* ─────────→ 临时开发分支，开发完成后删除
```

## 📋 分支说明

### 1. `main` - 官方镜像分支

**用途：** 跟踪官方TeslaMate仓库

**特点：**
- ✅ 始终保持与upstream/main同步
- ❌ 永远不在此分支直接开发
- ❌ 不包含任何自定义改动

**更新频率：** 每月或官方发布新版本时

**操作：**
```bash
git checkout main
git fetch upstream
git merge upstream/main --ff-only
```

---

### 2. `amap-geocoder` - 稳定功能分支

**用途：** 长期维护的高德地图功能稳定版本

**特点：**
- ✅ 包含所有稳定的高德地图功能
- ✅ 可直接用于生产部署
- ✅ 定期从main rebase，保持与官方同步
- ✅ 接收feature分支的合并

**分支策略：**
```bash
# 定期从main更新
git checkout amap-geocoder
git rebase main

# 接收feature分支的合并
git merge feature/new-feature --no-ff
```

**版本标记：**
```bash
# 在此分支上打标签
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0"
```

---

### 3. `feature/*` - 临时开发分支

**用途：** 新功能开发、bug修复、实验性改动

**命名规范：**
- `feature/new-geocoder` - 新功能
- `feature/fix-tile-config` - Bug修复
- `feature/improve-performance` - 改进优化

**生命周期：**
```bash
# 1. 从amap-geocoder创建
git checkout amap-geocoder
git checkout -b feature/new-feature

# 2. 开发和测试
git add .
git commit -m "feat: 实现新功能"

# 3. 合并到amap-geocoder
git checkout amap-geocoder
git merge feature/new-feature --no-ff

# 4. 删除feature分支
git branch -d feature/new-feature
git push origin --delete feature/new-feature
```

**特点：**
- ✅ 基于amap-geocoder创建
- ✅ 独立开发，不影响稳定分支
- ✅ 测试通过后合并
- ✅ 合并后立即删除

---

## 🔄 完整工作流

### 场景1: 同步官方更新

```bash
# Step 1: 更新main分支
git checkout main
git fetch upstream
git merge upstream/main --ff-only
git push origin main
git push gitlab main

# Step 2: Rebase amap-geocoder到最新main
git checkout amap-geocoder
git rebase main

# Step 3: 解决冲突（如果有）
# ... 解决冲突 ...
git rebase --continue

# Step 4: 推送
git push origin amap-geocoder --force-with-lease
git push gitlab amap-geocoder --force-with-lease

# Step 5: 创建版本标签
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0"
git push origin --tags
git push gitlab --tags
```

**使用自动化脚本：**
```bash
./scripts/sync-upstream.sh
```

---

### 场景2: 开发新功能

```bash
# Step 1: 从amap-geocoder创建feature分支
git checkout amap-geocoder
git checkout -b feature/add-baidu-maps

# Step 2: 开发功能
# ... 编码 ...
git add .
git commit -m "feat: 添加百度地图支持"

# Step 3: 推送到远程（可选，用于备份或协作）
git push origin feature/add-baidu-maps

# Step 4: 本地测试
# 运行测试，验证功能

# Step 5: 合并到amap-geocoder
git checkout amap-geocoder
git merge feature/add-baidu-maps --no-ff

# Step 6: 推送stable分支
git push origin amap-geocoder
git push gitlab amap-geocoder

# Step 7: 删除feature分支
git branch -d feature/add-baidu-maps
git push origin --delete feature/add-baidu-maps
git push gitlab --delete feature/add-baidu-maps
```

---

### 场景3: 修复Bug

```bash
# 紧急修复直接在amap-geocoder
git checkout amap-geocoder
git checkout -b feature/fix-urgent-bug

# 快速修复
git add .
git commit -m "fix: 修复紧急bug"

# 测试后立即合并
git checkout amap-geocoder
git merge feature/fix-urgent-bug --no-ff
git branch -d feature/fix-urgent-bug

# 推送
./scripts/push-all.sh
```

---

## 🏷️ 版本管理

### 标签策略

**格式：** `v<官方版本>-amap.<修订号>`

```bash
# 基于官方v2.1.2，第1个amap版本
v2.1.2-amap.1

# 基于官方v2.1.2，修复bug后的第2个版本
v2.1.2-amap.2

# 同步到官方v2.2.0
v2.2.0-amap.1
```

### 打标签流程

```bash
# 在amap-geocoder分支上
git checkout amap-geocoder

# 创建标签
git tag -a v2.2.0-amap.1 -m "
基于TeslaMate v2.2.0

新增功能:
- 高德地图逆地理编码
- 智能双模式地理编码
- Grafana地图瓦片配置

改进:
- 坐标系自动转换
- 多远程仓库支持
"

# 推送标签
./scripts/push-all.sh --tags
```

---

## 🚀 部署策略

### 开发环境

```yaml
# docker-compose.dev.yml
services:
  teslamate:
    build:
      context: .
      dockerfile: Dockerfile
    # 使用feature分支测试新功能
```

### 生产环境

```yaml
# docker-compose.yml
services:
  teslamate:
    image: your-registry/teslamate:v2.2.0-amap.1
    # 使用amap-geocoder分支的稳定版本标签
```

### 构建流程

```bash
# 从amap-geocoder构建稳定版本
git checkout amap-geocoder
docker build -t your-registry/teslamate:amap-latest .
docker build -t your-registry/teslamate:v2.2.0-amap.1 .

# 推送到仓库
docker push your-registry/teslamate:amap-latest
docker push your-registry/teslamate:v2.2.0-amap.1
```

---

## 📊 分支对比

| 分支 | 用途 | 生命周期 | 可部署 | 接收合并 |
|------|------|---------|--------|---------|
| `main` | 官方镜像 | 永久 | ❌ | ❌ |
| `amap-geocoder` | 稳定功能 | 永久 | ✅ | ✅ |
| `feature/*` | 新功能开发 | 临时 | ⚠️ 测试环境 | ❌ |

---

## ✅ 最佳实践

### 1. main分支
- ✅ 只从upstream更新
- ❌ 不直接commit
- ❌ 不合并其他分支

### 2. amap-geocoder分支
- ✅ 定期从main rebase
- ✅ 接收feature分支的合并
- ✅ 保持代码质量和测试覆盖
- ✅ 每次合并后打标签

### 3. feature分支
- ✅ 小而专注的改动
- ✅ 频繁commit
- ✅ 合并前充分测试
- ✅ 合并后立即删除

### 4. 提交信息规范

使用Conventional Commits：

```bash
feat: 添加新功能
fix: 修复bug
docs: 文档更新
refactor: 代码重构
test: 测试相关
chore: 构建/工具相关
```

### 5. 合并策略

```bash
# feature -> amap-geocoder: 使用--no-ff保留分支历史
git merge feature/xxx --no-ff

# main -> amap-geocoder: 使用rebase保持线性历史
git rebase main
```

---

## 🔄 迁移现有amap-geocoder

如果你当前有 `amap-geocoder` 分支，迁移步骤：

```bash
# 1. 重命名分支
git checkout amap-geocoder
git branch -m amap-geocoder

# 2. 更新远程分支
git push origin amap-geocoder
git push gitlab amap-geocoder

# 3. 删除旧的远程分支
git push origin --delete amap-geocoder
git push gitlab --delete amap-geocoder

# 4. 更新本地跟踪
git branch --set-upstream-to=origin/amap-geocoder
```

---

## 📖 相关命令速查

```bash
# 查看所有分支
git branch -a

# 查看分支历史
git log --graph --oneline --all

# 查看未合并的feature分支
git branch --no-merged amap-geocoder

# 清理已删除的远程分支
git remote prune origin
git remote prune gitlab

# 查看分支合并情况
git branch -v
```

---

**核心理念：main纯净，amap-geocoder稳定，feature灵活！** 🌟

