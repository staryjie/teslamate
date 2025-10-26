# 分支策略更新说明

## 📋 更新概要

**更新时间：** 2025-10-26  
**更新内容：** 从单一 `feature/amap-geocoder` 分支迁移到多层次分支策略

## 🎯 更新目标

将原有的单一功能分支架构升级为更灵活、更符合Git Flow的分支管理策略：

### 更新前

```
├── main (跟踪官方)
└── feature/amap-geocoder (所有自定义功能)
```

### 更新后

```
├── main (跟踪官方，纯净镜像)
├── amap-geocoder (长期稳定分支)
└── feature/* (临时开发分支)
```

## 📝 更新内容

### 1. 新增文档

| 文件 | 用途 |
|------|------|
| `BRANCH_STRATEGY.md` | ⭐ 详细的分支策略说明和完整工作流 |
| `BRANCH_MIGRATION.md` | 从旧分支迁移的详细指南 |
| `BRANCH_STRATEGY_UPDATE.md` | 本文件，更新说明 |

### 2. 更新的脚本

| 脚本 | 更改内容 |
|------|---------|
| `scripts/sync-upstream.sh` | `FEATURE_BRANCH` → `STABLE_BRANCH="amap-geocoder"` |
| `scripts/push-all.sh` | 支持 feature/* 模式识别 |
| `scripts/update-branch-refs.sh` | 新增：批量更新分支引用工具 |

### 3. 更新的文档

所有文档中的 `feature/amap-geocoder` 引用已全部更新为 `amap-geocoder`：

- ✅ `GIT_WORKFLOW.md`
- ✅ `QUICK_SYNC_GUIDE.md`
- ✅ `MULTI_REMOTE_SETUP.md`
- ✅ `scripts/README.md`
- ✅ `scripts/setup-gitlab.sh`

## 🔄 迁移步骤（用户需要做的）

### 快速迁移（推荐）

```bash
# 1. 重命名本地分支
git checkout feature/amap-geocoder
git branch -m amap-geocoder

# 2. 推送并清理远程
git push origin --delete feature/amap-geocoder
git push gitlab --delete feature/amap-geocoder
git push origin amap-geocoder
git push gitlab amap-geocoder

# 3. 设置上游跟踪
git branch --set-upstream-to=origin/amap-geocoder

# 完成！
```

详细指南：请参见 [BRANCH_MIGRATION.md](BRANCH_MIGRATION.md)

## ✅ 新的工作流

### 场景1: 同步官方更新

```bash
./scripts/sync-upstream.sh
# 脚本会自动更新 main 和 amap-geocoder
```

### 场景2: 开发新功能

```bash
# 创建临时feature分支
git checkout amap-geocoder
git checkout -b feature/add-baidu-maps

# 开发...
git add .
git commit -m "feat: 添加百度地图支持"

# 合并到稳定分支
git checkout amap-geocoder
git merge feature/add-baidu-maps --no-ff

# 推送
./scripts/push-all.sh

# 清理feature分支
git branch -d feature/add-baidu-maps
git push origin --delete feature/add-baidu-maps
git push gitlab --delete feature/add-baidu-maps
```

### 场景3: 版本发布

```bash
git checkout amap-geocoder
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0"
./scripts/push-all.sh --tags
```

## 📊 优势对比

### 旧策略的问题

❌ 所有功能混在一个 feature 分支  
❌ 无法区分稳定功能和实验性功能  
❌ 难以管理多个并行开发的功能  
❌ 分支名称暗示是临时的，但实际是长期的  

### 新策略的优势

✅ 清晰的分支职责划分  
✅ `amap-geocoder` 作为长期稳定分支  
✅ `feature/*` 用于临时开发，开发完成后删除  
✅ 更容易管理多个并行功能  
✅ 符合 Git Flow 最佳实践  
✅ 更清晰的版本管理和发布流程  

## 🛠️ 技术细节

### 分支重命名不会丢失任何东西

重命名分支只是改变了分支指针的名称，所有提交历史、标签、工作区都完全保留：

```bash
# 重命名前
feature/amap-geocoder → commit abc123

# 重命名后
amap-geocoder → commit abc123  # 完全相同的提交
```

### 自动化脚本已适配

所有脚本已更新为使用新分支名：

```bash
# scripts/sync-upstream.sh
-FEATURE_BRANCH="feature/amap-geocoder"
+STABLE_BRANCH="amap-geocoder"
```

### 文档全面更新

使用 `sed` 批量替换了所有文档中的引用：

```bash
sed -i 's/feature\/amap-geocoder/amap-geocoder/g' \
    ./GIT_WORKFLOW.md \
    ./scripts/README.md \
    # ... 其他文件
```

## 🔍 验证方法

### 检查脚本是否正确更新

```bash
# 应该输出：STABLE_BRANCH="amap-geocoder"
grep "STABLE_BRANCH\|FEATURE_BRANCH" scripts/sync-upstream.sh
```

### 检查文档是否还有旧引用

```bash
# 应该没有输出（除了本文档）
grep -r "feature/amap-geocoder" . \
    --include="*.md" \
    --include="*.sh" \
    --exclude="BRANCH_STRATEGY_UPDATE.md"
```

### 测试脚本运行

```bash
# 显示帮助应该提到 amap-geocoder
./scripts/sync-upstream.sh --help

# 显示推送目标
./scripts/push-all.sh
```

## 📚 推荐阅读顺序

1. **[BRANCH_MIGRATION.md](BRANCH_MIGRATION.md)** - 先执行迁移
2. **[BRANCH_STRATEGY.md](BRANCH_STRATEGY.md)** - 理解新的工作流
3. **[scripts/README.md](scripts/README.md)** - 了解脚本使用
4. **[QUICK_SYNC_GUIDE.md](QUICK_SYNC_GUIDE.md)** - 日常参考

## ❓ 常见问题

### Q: 我必须马上迁移吗？

A: 不强制，但建议尽快迁移以获得更好的开发体验。如果暂时不迁移，现有的 `feature/amap-geocoder` 仍然可以工作，但脚本会使用新名称。

### Q: 迁移会影响我的提交历史吗？

A: 不会。分支重命名只改变名称，不改变任何提交、标签或历史。

### Q: 我可以同时保留两个分支吗？

A: 技术上可以，但不推荐。建议用标签作为备份：

```bash
git tag backup-feature-amap-geocoder feature/amap-geocoder
```

### Q: 迁移后如何确认成功？

A: 运行以下命令：

```bash
git branch -a  # 应该看到 amap-geocoder
./scripts/sync-upstream.sh  # 应该正常工作
```

### Q: 如果我有多个feature分支怎么办？

A: 完美！新策略就是为此设计的。保持它们的 `feature/*` 命名，逐个合并到 `amap-geocoder`。

## 🎯 总结

这次更新带来了：

✅ **更清晰的分支职责**  
✅ **更灵活的开发流程**  
✅ **更符合Git最佳实践**  
✅ **完整的自动化支持**  
✅ **详细的文档指导**  

## 🚀 下一步

1. 阅读 [BRANCH_MIGRATION.md](BRANCH_MIGRATION.md)
2. 执行分支迁移（3个命令，2分钟完成）
3. 测试新工作流
4. 开始享受更流畅的开发体验！

---

**如有疑问，请参考详细文档或查看脚本源码。** 📖

