# 文档整理说明

## 📋 整理概述

**日期**: 2025-10-26  
**目的**: 将项目文档按功能分类，提高文档可维护性和可查找性

---

## 🗂️ 新的文档结构

### 根目录 (`/`)
只保留核心文档：
```
├── README.md          # 项目主 README
├── CHANGELOG.md       # 更新日志
└── SECURITY.md        # 安全政策
```

### 文档目录 (`docs/`)
所有专项文档归类到此：
```
docs/
├── README.md          # 文档索引（快速导航）
│
├── amap/              # 高德地图功能
│   ├── README_AMAP.md
│   ├── GEOCODER_PROVIDERS.md
│   ├── AMAP_GEOCODER_VERIFICATION.md
│   ├── GRAFANA_MAP_DASHBOARDS.md
│   └── DASHBOARD_TRANSLATION_SUMMARY.md
│
├── build/             # 构建与发布
│   ├── BUILD_QUICKSTART.md
│   ├── BUILD_GUIDE.md
│   ├── BUILD_TROUBLESHOOTING.md
│   └── RELEASE_PROCESS.md
│
└── development/       # 开发工作流
    ├── GIT_WORKFLOW.md
    ├── QUICK_SYNC_GUIDE.md
    ├── BRANCH_STRATEGY.md
    ├── BRANCH_MIGRATION.md
    ├── BRANCH_STRATEGY_UPDATE.md
    ├── MULTI_REMOTE_SETUP.md
    └── CHANGES_SUMMARY.md
```

---

## 📊 文档分类

### 1️⃣ 高德地图功能 (amap/)

**5 个文档**

| 文档 | 说明 |
|------|------|
| README_AMAP.md | 高德地图功能总览 |
| GEOCODER_PROVIDERS.md | 地理编码服务配置 |
| AMAP_GEOCODER_VERIFICATION.md | 配置验证报告 |
| GRAFANA_MAP_DASHBOARDS.md | Grafana 地图配置 |
| DASHBOARD_TRANSLATION_SUMMARY.md | Dashboard 中文翻译 |

### 2️⃣ 构建与发布 (build/)

**4 个文档**

| 文档 | 说明 |
|------|------|
| BUILD_QUICKSTART.md | 快速构建指南 |
| BUILD_GUIDE.md | 详细构建步骤 |
| BUILD_TROUBLESHOOTING.md | 构建问题排查 |
| RELEASE_PROCESS.md | 发布流程 |

### 3️⃣ 开发工作流 (development/)

**7 个文档**

| 文档 | 说明 |
|------|------|
| GIT_WORKFLOW.md | Git 工作流完整指南 |
| QUICK_SYNC_GUIDE.md | 快速同步上游 |
| BRANCH_STRATEGY.md | 分支策略说明 |
| BRANCH_MIGRATION.md | 分支迁移指南 |
| BRANCH_STRATEGY_UPDATE.md | 策略更新记录 |
| MULTI_REMOTE_SETUP.md | 多远程仓库配置 |
| CHANGES_SUMMARY.md | 变更总结 |

---

## 🔄 文件移动记录

### 从根目录移动到 docs/amap/
```bash
AMAP_GEOCODER_VERIFICATION.md      → docs/amap/
GEOCODER_PROVIDERS.md              → docs/amap/
README_AMAP.md                     → docs/amap/
DASHBOARD_TRANSLATION_SUMMARY.md   → docs/amap/
GRAFANA_MAP_DASHBOARDS.md          → docs/amap/
```

### 从根目录移动到 docs/build/
```bash
BUILD_GUIDE.md                     → docs/build/
BUILD_QUICKSTART.md                → docs/build/
BUILD_TROUBLESHOOTING.md           → docs/build/
RELEASE_PROCESS.md                 → docs/build/
```

### 从根目录移动到 docs/development/
```bash
BRANCH_MIGRATION.md                → docs/development/
BRANCH_STRATEGY.md                 → docs/development/
BRANCH_STRATEGY_UPDATE.md          → docs/development/
GIT_WORKFLOW.md                    → docs/development/
QUICK_SYNC_GUIDE.md                → docs/development/
MULTI_REMOTE_SETUP.md              → docs/development/
CHANGES_SUMMARY.md                 → docs/development/
```

---

## ✅ 整理成果

### 清理的临时文件
- ✅ 删除 5 个 dashboard 备份目录
- ✅ 删除导出的 dashboards 压缩包
- ✅ 删除 SQL 备份文件
- ✅ 删除 4 个旧版翻译脚本
- ✅ 删除临时文档

### 组织的文档
- ✅ 16 个文档移至 `docs/` 目录
- ✅ 按功能分为 3 个子目录
- ✅ 创建文档索引 (`docs/README.md`)
- ✅ 根目录保持简洁（仅 3 个核心文档）

---

## 📖 使用新结构

### 查找文档

1. **快速导航**: 查看 [docs/README.md](README.md)
2. **按主题浏览**: 进入对应子目录
3. **全文搜索**: 使用 `grep -r "关键词" docs/`

### 添加新文档

1. 确定文档类别（高德/构建/开发）
2. 放入对应的 `docs/` 子目录
3. 更新 `docs/README.md` 索引

---

## 🎯 优势

### 之前（混乱）
```
根目录/
├── README.md
├── CHANGELOG.md
├── SECURITY.md
├── AMAP_GEOCODER_VERIFICATION.md
├── BUILD_GUIDE.md
├── BUILD_QUICKSTART.md
├── BUILD_TROUBLESHOOTING.md
├── BRANCH_MIGRATION.md
├── BRANCH_STRATEGY.md
├── ... (共 19 个 .md 文件)
```
❌ 文件众多，难以查找  
❌ 没有分类，不易维护  
❌ 根目录混乱

### 现在（有序）
```
根目录/
├── README.md           # 项目主页
├── CHANGELOG.md        # 更新日志
├── SECURITY.md         # 安全政策
└── docs/               # 所有文档
    ├── README.md       # 文档索引
    ├── amap/           # 5 个高德地图文档
    ├── build/          # 4 个构建文档
    └── development/    # 7 个开发文档
```
✅ 结构清晰，易于查找  
✅ 按功能分类，便于维护  
✅ 根目录简洁

---

## 🔗 相关链接

- [文档索引](README.md) - 快速查找所有文档
- [高德地图总览](amap/README_AMAP.md) - 功能介绍
- [快速构建](build/BUILD_QUICKSTART.md) - 开始构建
- [Git 工作流](development/GIT_WORKFLOW.md) - 开发指南

---

## 📝 维护建议

1. **新文档归类**
   - 高德地图相关 → `docs/amap/`
   - 构建/发布相关 → `docs/build/`
   - Git/开发相关 → `docs/development/`

2. **更新索引**
   - 新增文档后，更新 `docs/README.md`
   - 确保文档链接正确

3. **定期清理**
   - 删除过时文档
   - 合并重复内容
   - 更新文档索引

---

**整理完成！** 🎉

现在项目文档结构清晰，易于查找和维护。

