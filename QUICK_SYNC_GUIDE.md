# 🚀 快速同步指南

> 如何在5分钟内同步官方TeslaMate更新到你的高德地图版本

## 📋 TL;DR (太长不看版)

```bash
# 一键同步（推荐）
./scripts/sync-upstream.sh

# 或者手动3步走
git checkout main && git fetch upstream && git merge upstream/main --ff-only
git checkout amap-geocoder && git rebase main
git push origin amap-geocoder --force-with-lease
```

## 🎯 核心概念

```
官方仓库 ────→ 你的main分支 ────→ 你的feature分支
(upstream)      (纯净跟踪)       (高德地图功能)
```

**金科玉律：**
- ✅ main分支永远不改，只跟踪官方
- ✅ feature分支定期rebase到main
- ✅ 所有自定义改动只在feature分支

## 🔧 首次设置（只需一次）

### 基础设置

```bash
# 1. 添加官方仓库为upstream
cd /data/Code/teslamate
git remote add upstream https://github.com/teslamate-org/teslamate.git

# 2. 验证
git remote -v
# 应该看到 origin (你的fork) 和 upstream (官方)

# ✅ 完成！
```

### 添加GitLab（可选，推荐）

如果你也在GitLab上维护仓库：

```bash
# 方式1: 使用交互式向导（推荐）
./scripts/setup-gitlab.sh

# 方式2: 手动添加
git remote add gitlab https://gitlab.com/your-username/teslamate.git
# 或使用SSH
git remote add gitlab git@gitlab.com:your-username/teslamate.git

# 首次推送
git push gitlab --all
git push gitlab --tags
```

## 🔄 日常同步（推荐方式）

### 方式1: 使用自动化脚本 ⭐

```bash
./scripts/sync-upstream.sh
```

脚本会自动：
- ✅ 检查upstream配置
- ✅ 保存未提交的改动
- ✅ 更新main分支
- ✅ Rebase feature分支
- ✅ 处理冲突提示
- ✅ 创建安全备份
- ✅ 推送到远程（GitHub + GitLab）

### 方式2: 手动命令

```bash
# Step 1: 更新main分支
git checkout main
git fetch upstream
git merge upstream/main --ff-only
git push origin main
git push gitlab main  # 如果使用GitLab

# Step 2: Rebase feature分支
git checkout amap-geocoder
git rebase main

# Step 3: 推送（如果rebase成功）
git push origin amap-geocoder --force-with-lease
git push gitlab amap-geocoder --force-with-lease  # 如果使用GitLab

# 或使用快捷脚本同时推送到两个仓库
./scripts/push-all.sh --force
```

## ⚠️ 遇到冲突？

### 常见冲突文件和解决方案

#### 1. `lib/teslamate/locations.ex`

```bash
# 冲突标记：
<<<<<<< HEAD
  @geocoder (case Mix.env() do
               :test -> GeocoderMock
               _ -> GeocoderFactory.get_geocoder()  # 你的改动
             end)
=======
  @geocoder (case Mix.env() do
               :test -> GeocoderMock
               _ -> Geocoder  # 官方原始
             end)
>>>>>>> main

# 解决方案：保留你的改动
@geocoder (case Mix.env() do
             :test -> GeocoderMock
             _ -> GeocoderFactory.get_geocoder()
           end)
```

#### 2. `config/runtime.exs`

```bash
# 解决方案：保留官方改动 + 你的geocoder配置块
# 你的配置通常在文件末尾，保持独立即可
```

#### 3. `grafana/Dockerfile`

```bash
# 解决方案：合并官方基础镜像更新 + 你的脚本配置
# 确保保留：
# - COPY configure-map-tiles.sh
# - COPY entrypoint.sh
# - ENTRYPOINT 行
```

### 冲突解决步骤

```bash
# 1. 查看冲突文件
git status

# 2. 编辑并解决冲突
vim <冲突文件>

# 3. 标记为已解决
git add <冲突文件>

# 4. 继续rebase
git rebase --continue

# 5. 如果还有冲突，重复2-4

# 如果搞砸了，放弃重来
git rebase --abort
```

## 🏷️ 版本标记

```bash
# 同步后创建新版本标签
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0，添加高德地图支持"

# 推送标签到所有仓库
git push origin v2.2.0-amap.1
git push gitlab v2.2.0-amap.1  # 如果使用GitLab

# 或使用快捷方式
./scripts/push-all.sh --tags
```

**标签格式：** `v<官方版本>-amap.<修订号>`

## 🐳 Docker构建

```bash
# 从feature分支构建
git checkout amap-geocoder
docker-compose build

# 或构建并标记版本
docker build -t your-registry/teslamate:v2.2.0-amap.1 .
docker build -t your-registry/teslamate:amap-latest .
```

## 📅 同步频率建议

| 频率 | 适用场景 |
|------|---------|
| 每周 | 积极跟进官方更新 |
| 每月 | 平衡维护成本 ⭐ 推荐 |
| 每次官方发布 | 需要最新功能 |

## 🆘 紧急恢复

### 如果Rebase搞砸了

```bash
# 方法1: 使用备份分支（自动脚本创建的）
git checkout amap-geocoder-backup-YYYYMMDD-HHMMSS
git branch -D amap-geocoder
git checkout -b amap-geocoder

# 方法2: 使用reflog回退
git reflog  # 找到rebase之前的提交
git reset --hard HEAD@{n}  # n是reflog中的编号

# 方法3: 从远程重新拉取
git fetch origin
git reset --hard origin/amap-geocoder
```

### 如果推送冲突

```bash
# 远程分支被其他人更新了
git fetch origin
git rebase origin/amap-geocoder

# 或者直接覆盖（谨慎！确认没有其他人的提交）
git push origin amap-geocoder --force
```

## ✅ 同步后检查清单

- [ ] 代码编译通过: `mix compile`
- [ ] 测试运行通过: `mix test`
- [ ] Docker镜像构建成功: `docker-compose build`
- [ ] 本地测试环境验证功能正常
- [ ] 更新CHANGELOG（如果有）
- [ ] 创建版本标签
- [ ] 推送到生产环境

## 📊 查看同步状态

```bash
# 查看当前分支
git branch --show-current

# 查看main分支落后多少提交
git fetch upstream
git rev-list --count main..upstream/main

# 查看feature分支基于哪个main提交
git merge-base amap-geocoder main

# 查看你的自定义提交
git log main..amap-geocoder --oneline
```

## 🔗 相关文档

- 详细工作流: [`GIT_WORKFLOW.md`](./GIT_WORKFLOW.md)
- 多仓库管理: [`MULTI_REMOTE_SETUP.md`](./MULTI_REMOTE_SETUP.md) ⭐ 新增
- 地理编码配置: [`GEOCODER_PROVIDERS.md`](./GEOCODER_PROVIDERS.md)
- 地图Dashboard配置: [`GRAFANA_MAP_DASHBOARDS.md`](./GRAFANA_MAP_DASHBOARDS.md)

## 💡 Pro Tips

1. **定期小步同步** > 积累大量差异后一次性同步
2. **保持自定义改动最小化** - 能扩展就不修改
3. **用新文件实现功能** - 减少冲突概率
4. **记录改动原因** - 提交消息写清楚为什么改
5. **考虑贡献回官方** - 减少维护负担
6. **多仓库备份** - GitHub + GitLab 双保险 ⭐
7. **使用快捷脚本** - `./scripts/push-all.sh` 一键推送到所有仓库

## 🎓 学习资源

```bash
# 练习Git操作（安全环境）
git checkout -b test-sync
# ... 练习各种操作 ...
git checkout amap-geocoder
git branch -D test-sync
```

---

**记住：main纯净，feature独立，定期rebase，天下太平！** 🌟

