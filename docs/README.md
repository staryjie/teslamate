# TeslaMate 文档中心

## 📚 文档索引

本目录包含 TeslaMate 项目的所有文档，按功能分类整理。

---

## 🗺️ 高德地图功能 (`amap/`)

与高德地图集成相关的文档。

| 文档 | 说明 |
|------|------|
| [README_AMAP.md](amap/README_AMAP.md) | 高德地图功能总览 |
| [GEOCODER_PROVIDERS.md](amap/GEOCODER_PROVIDERS.md) | 地理编码服务配置指南 |
| [AMAP_GEOCODER_VERIFICATION.md](amap/AMAP_GEOCODER_VERIFICATION.md) | 高德地图配置验证报告 |
| [GRAFANA_MAP_DASHBOARDS.md](amap/GRAFANA_MAP_DASHBOARDS.md) | Grafana 地图瓦片配置 |
| [DASHBOARD_TRANSLATION_SUMMARY.md](amap/DASHBOARD_TRANSLATION_SUMMARY.md) | Dashboard 中文翻译总结 |

---

## 🏗️ 构建与发布 (`build/`)

Docker 镜像构建和项目发布相关文档。

| 文档 | 说明 |
|------|------|
| [BUILD_QUICKSTART.md](build/BUILD_QUICKSTART.md) | 快速构建指南 ⚡ |
| [BUILD_GUIDE.md](build/BUILD_GUIDE.md) | 详细构建指南 📖 |
| [BUILD_TROUBLESHOOTING.md](build/BUILD_TROUBLESHOOTING.md) | 构建问题排查 🔧 |
| [RELEASE_PROCESS.md](build/RELEASE_PROCESS.md) | 发布流程文档 🚀 |

---

## 💻 开发工作流 (`development/`)

Git 工作流和分支管理相关文档。

| 文档 | 说明 |
|------|------|
| [GIT_WORKFLOW.md](development/GIT_WORKFLOW.md) | Git 工作流完整指南 📘 |
| [QUICK_SYNC_GUIDE.md](development/QUICK_SYNC_GUIDE.md) | 快速同步上游指南 ⚡ |
| [BRANCH_STRATEGY.md](development/BRANCH_STRATEGY.md) | 分支策略说明 🌿 |
| [BRANCH_MIGRATION.md](development/BRANCH_MIGRATION.md) | 分支迁移指南 |
| [BRANCH_STRATEGY_UPDATE.md](development/BRANCH_STRATEGY_UPDATE.md) | 分支策略更新记录 |
| [MULTI_REMOTE_SETUP.md](development/MULTI_REMOTE_SETUP.md) | 多远程仓库配置 |
| [CHANGES_SUMMARY.md](development/CHANGES_SUMMARY.md) | 变更总结 |

---

## 📂 快速导航

### 🚀 快速开始

如果您是新用户，建议按以下顺序阅读：

1. **了解项目**: [../README.md](../README.md) - 项目主 README
2. **高德地图**: [amap/README_AMAP.md](amap/README_AMAP.md) - 高德地图功能说明
3. **构建镜像**: [build/BUILD_QUICKSTART.md](build/BUILD_QUICKSTART.md) - 快速构建指南
4. **Git 工作流**: [development/QUICK_SYNC_GUIDE.md](development/QUICK_SYNC_GUIDE.md) - 快速同步指南

### 🔧 常见任务

#### 配置高德地图
1. 阅读 [GEOCODER_PROVIDERS.md](amap/GEOCODER_PROVIDERS.md)
2. 配置环境变量
3. 验证配置 [AMAP_GEOCODER_VERIFICATION.md](amap/AMAP_GEOCODER_VERIFICATION.md)

#### 构建 Docker 镜像
1. 快速构建: [BUILD_QUICKSTART.md](build/BUILD_QUICKSTART.md)
2. 详细步骤: [BUILD_GUIDE.md](build/BUILD_GUIDE.md)
3. 问题排查: [BUILD_TROUBLESHOOTING.md](build/BUILD_TROUBLESHOOTING.md)

#### 同步上游更新
1. 快速同步: [QUICK_SYNC_GUIDE.md](development/QUICK_SYNC_GUIDE.md)
2. 详细工作流: [GIT_WORKFLOW.md](development/GIT_WORKFLOW.md)
3. 分支策略: [BRANCH_STRATEGY.md](development/BRANCH_STRATEGY.md)

#### Dashboard 翻译
1. 查看翻译总结: [DASHBOARD_TRANSLATION_SUMMARY.md](amap/DASHBOARD_TRANSLATION_SUMMARY.md)
2. 使用翻译脚本: `scripts/translate-dashboards-comprehensive.py`

---

## 📖 文档目录结构

```
docs/
├── README.md (本文件)
│
├── amap/                              # 高德地图功能
│   ├── README_AMAP.md                 # 功能总览 ⭐
│   ├── GEOCODER_PROVIDERS.md          # 地理编码配置
│   ├── AMAP_GEOCODER_VERIFICATION.md  # 配置验证
│   ├── GRAFANA_MAP_DASHBOARDS.md      # Grafana 地图
│   └── DASHBOARD_TRANSLATION_SUMMARY.md # 中文翻译
│
├── build/                             # 构建与发布
│   ├── BUILD_QUICKSTART.md            # 快速构建 ⚡
│   ├── BUILD_GUIDE.md                 # 详细指南
│   ├── BUILD_TROUBLESHOOTING.md       # 问题排查
│   └── RELEASE_PROCESS.md             # 发布流程
│
└── development/                       # 开发工作流
    ├── GIT_WORKFLOW.md                # Git 工作流 ⭐
    ├── QUICK_SYNC_GUIDE.md            # 快速同步 ⚡
    ├── BRANCH_STRATEGY.md             # 分支策略
    ├── BRANCH_MIGRATION.md            # 分支迁移
    ├── BRANCH_STRATEGY_UPDATE.md      # 策略更新
    ├── MULTI_REMOTE_SETUP.md          # 多远程仓库
    └── CHANGES_SUMMARY.md             # 变更总结
```

---

## 🔍 按主题查找

### 高德地图
- 配置指南: [amap/GEOCODER_PROVIDERS.md](amap/GEOCODER_PROVIDERS.md)
- 验证配置: [amap/AMAP_GEOCODER_VERIFICATION.md](amap/AMAP_GEOCODER_VERIFICATION.md)
- 地图瓦片: [amap/GRAFANA_MAP_DASHBOARDS.md](amap/GRAFANA_MAP_DASHBOARDS.md)

### Docker 构建
- 快速开始: [build/BUILD_QUICKSTART.md](build/BUILD_QUICKSTART.md)
- 完整指南: [build/BUILD_GUIDE.md](build/BUILD_GUIDE.md)
- 故障排查: [build/BUILD_TROUBLESHOOTING.md](build/BUILD_TROUBLESHOOTING.md)

### Git 管理
- 工作流程: [development/GIT_WORKFLOW.md](development/GIT_WORKFLOW.md)
- 分支策略: [development/BRANCH_STRATEGY.md](development/BRANCH_STRATEGY.md)
- 同步上游: [development/QUICK_SYNC_GUIDE.md](development/QUICK_SYNC_GUIDE.md)

### Grafana 定制
- Dashboard 翻译: [amap/DASHBOARD_TRANSLATION_SUMMARY.md](amap/DASHBOARD_TRANSLATION_SUMMARY.md)
- 地图配置: [amap/GRAFANA_MAP_DASHBOARDS.md](amap/GRAFANA_MAP_DASHBOARDS.md)

---

## 🆕 最近更新

- 2025-10-26: 完成所有 Dashboard 的中文翻译
- 2025-10-26: 高德地图 Geocoder 配置验证完成
- 2025-10-26: 文档目录重新整理

---

## 📞 获取帮助

- **项目主页**: [../README.md](../README.md)
- **问题反馈**: 请在项目 Issues 中提出
- **讨论交流**: 请使用项目 Discussions

---

## 📝 贡献文档

如果您想改进文档：

1. 确保文档放在正确的目录下
2. 使用清晰的标题和目录结构
3. 添加实用的示例和命令
4. 更新本 README 的索引

---

**快速入口**：
- 🚀 [高德地图总览](amap/README_AMAP.md)
- ⚡ [快速构建](build/BUILD_QUICKSTART.md)
- 📘 [Git 工作流](development/GIT_WORKFLOW.md)

