# TeslaMate 高德地图扩展 🚗🗺️

## 📖 简介

这是TeslaMate的一个Fork版本，添加了对**高德地图（Amap）**的支持，专为中国用户优化。

### ✨ 主要功能

1. **逆地理编码** - 使用高德地图API将GPS坐标转换为地址
2. **智能双模式** - 自动识别中国境内/境外，选择最佳服务
3. **Grafana地图瓦片** - Dashboard中的地图可使用高德瓦片服务
4. **坐标系转换** - 自动处理WGS-84与GCJ-02坐标系转换

## 🌳 分支策略

本项目采用多层次分支管理：

```
├── main              # 跟踪官方TeslaMate，纯净镜像
├── amap-geocoder     # 长期稳定分支，包含高德地图功能 ⭐
└── feature/*         # 临时开发分支，测试通过后合并删除
```

**推荐使用：** `amap-geocoder` 分支（稳定可靠）

## 🚀 快速开始

### 1. 获取API Key

访问[高德开放平台](https://console.amap.com/dev/key/app)申请：
- **Web服务API** 类型
- 用于逆地理编码

### 2. Docker部署

```yaml
# docker-compose.yml
services:
  teslamate:
    image: your-registry/teslamate:amap-latest
    environment:
      # 地理编码配置
      GEOCODER_PROVIDER: dual    # osm|amap|dual
      AMAP_API_KEY: your-api-key-here
      
  grafana:
    environment:
      # 地图瓦片配置
      GRAFANA_MAP_TILE_PROVIDER: amap  # osm|amap|custom
```

### 3. 启动服务

```bash
docker-compose up -d
```

## 📋 配置选项

### 地理编码模式（TeslaMate容器）

| 模式 | 说明 | 适用场景 |
|------|------|---------|
| `osm` | OpenStreetMap | 默认，全球通用 |
| `amap` | 高德地图 | 主要在中国使用 |
| `dual` | 智能双模式 | **推荐**，自动选择 |

### 地图瓦片服务（Grafana容器）

| 提供商 | API Key | 说明 |
|--------|---------|------|
| `osm` | ❌ 不需要 | OpenStreetMap瓦片 |
| `amap` | ❌ 不需要 | 高德公开瓦片服务 |
| `custom` | 视服务而定 | 自定义瓦片URL |

## 📚 完整文档

### 功能文档

| 文档 | 说明 |
|------|------|
| [GEOCODER_PROVIDERS.md](GEOCODER_PROVIDERS.md) | ⭐ 地理编码和地图瓦片配置详解 |
| [GRAFANA_MAP_DASHBOARDS.md](GRAFANA_MAP_DASHBOARDS.md) | Grafana地图Dashboard列表 |
| [docker-compose.example.yml](docker-compose.example.yml) | 配置示例文件 |

### 分支管理文档

| 文档 | 说明 |
|------|------|
| [BRANCH_STRATEGY.md](BRANCH_STRATEGY.md) | ⭐ 分支策略和开发工作流 |
| [BRANCH_MIGRATION.md](BRANCH_MIGRATION.md) | 从旧分支迁移指南 |
| [GIT_WORKFLOW.md](GIT_WORKFLOW.md) | 详细的Git工作流程 |
| [QUICK_SYNC_GUIDE.md](QUICK_SYNC_GUIDE.md) | 快速同步参考 |
| [MULTI_REMOTE_SETUP.md](MULTI_REMOTE_SETUP.md) | 多远程仓库配置 |

### 自动化工具

| 脚本 | 说明 |
|------|------|
| [scripts/sync-upstream.sh](scripts/sync-upstream.sh) | ⭐ 自动同步官方更新 |
| [scripts/push-all.sh](scripts/push-all.sh) | 推送到所有远程仓库 |
| [scripts/setup-gitlab.sh](scripts/setup-gitlab.sh) | 配置GitLab远程仓库 |
| [scripts/README.md](scripts/README.md) | 脚本详细说明 |

## 🔧 开发者指南

### 同步官方更新

```bash
# 一键同步官方TeslaMate更新
./scripts/sync-upstream.sh
```

### 开发新功能

```bash
# 1. 创建feature分支
git checkout amap-geocoder
git checkout -b feature/new-feature

# 2. 开发并测试
git add .
git commit -m "feat: 新功能"

# 3. 合并到稳定分支
git checkout amap-geocoder
git merge feature/new-feature --no-ff

# 4. 推送
./scripts/push-all.sh

# 5. 删除feature分支
git branch -d feature/new-feature
```

### 版本发布

```bash
# 在amap-geocoder分支打标签
git checkout amap-geocoder
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0"
./scripts/push-all.sh --tags
```

## 🌍 坐标系说明

### 为什么需要坐标系转换？

中国法律要求地图服务商对真实GPS坐标进行加密偏移（GCJ-02），俗称"火星坐标系"。

- **WGS-84** - GPS标准坐标系（Tesla车辆使用）
- **GCJ-02** - 中国加密坐标系（高德地图使用）

本项目会自动处理坐标转换，无需手动操作。

## 🆚 与官方版本的区别

### 官方TeslaMate

✅ 全球通用  
✅ 开箱即用  
❌ 中国境内地址识别不准确  
❌ 中国地图瓦片加载慢  

### 本Fork版本（amap-geocoder分支）

✅ 全球通用  
✅ 中国境内地址精准  
✅ 地图加载快速  
✅ 智能双模式，自动选择  
✅ 定期同步官方更新  

## 🏷️ 版本说明

### 标签格式

```
v<官方版本>-amap.<修订号>
```

示例：
- `v2.2.0-amap.1` - 基于官方v2.2.0的第1个amap版本
- `v2.2.0-amap.2` - 修复bug后的第2个版本
- `v2.3.0-amap.1` - 同步到官方v2.3.0

### 当前版本

查看最新版本：
```bash
git tag -l "v*-amap.*" | sort -V | tail -1
```

## 🔒 隐私和安全

### API Key管理

- ✅ 通过环境变量传入，不写入代码
- ✅ 不包含在Docker镜像中
- ✅ 可随时更换
- ✅ 只在启用高德服务时需要

### 数据安全

- 地理编码请求直接发送到高德服务器
- 本地缓存地址数据，减少API调用
- 遵守高德地图使用条款

## 🤝 贡献

欢迎提交Issue和Pull Request！

### 贡献流程

1. Fork本仓库
2. 创建feature分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'feat: 添加某个功能'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建Pull Request到 `amap-geocoder` 分支

### 提交规范

使用[Conventional Commits](https://www.conventionalcommits.org/)：

```
feat: 新功能
fix: Bug修复
docs: 文档更新
refactor: 代码重构
test: 测试相关
chore: 构建/工具相关
```

## 📄 许可证

本项目基于[官方TeslaMate](https://github.com/teslamate-org/teslamate)，遵循相同的MIT许可证。

## 🙏 致谢

- [TeslaMate官方项目](https://github.com/teslamate-org/teslamate)
- [高德开放平台](https://lbs.amap.com/)
- 所有贡献者

## 💬 反馈

遇到问题？有建议？

1. 查看[文档目录](#-完整文档)
2. 搜索现有[Issues](../../issues)
3. 创建新Issue

---

## 🗺️ 效果对比

### OpenStreetMap（官方版本）
```
地址: Unknown, 未知, China
精度: ⭐⭐
加载速度: ⭐⭐（中国）
```

### 高德地图（本版本）
```
地址: 浙江省杭州市西湖区某某路123号
精度: ⭐⭐⭐⭐⭐
加载速度: ⭐⭐⭐⭐⭐
```

## 🚦 状态

- ✅ 核心功能完成
- ✅ 测试通过
- ✅ 文档完善
- ✅ 生产可用
- 🔄 持续维护中

## 📞 联系方式

- **项目主页**: [你的仓库URL]
- **官方TeslaMate**: https://github.com/teslamate-org/teslamate
- **高德开放平台**: https://lbs.amap.com/

---

**Made with ❤️ for Tesla owners in China** 🇨🇳

⭐ 觉得有用？给个Star吧！

## ⚡ 快速参考

### 常用命令

```bash
# 同步官方更新
./scripts/sync-upstream.sh

# 查看当前配置
docker-compose config

# 查看日志
docker-compose logs -f teslamate

# 重启服务
docker-compose restart

# 查看分支
git branch -a

# 切换到稳定分支
git checkout amap-geocoder
```

### 故障排查

| 问题 | 解决方案 |
|------|---------|
| 地址显示为Unknown | 检查API Key配置 |
| 地图无法加载 | 检查网络连接和瓦片提供商 |
| 坐标偏移 | 确保已启用坐标系转换 |
| 同步失败 | 查看[GIT_WORKFLOW.md](GIT_WORKFLOW.md) |

---

**准备好开始了吗？** 🚀

```bash
# 三步开始使用
git clone your-repo-url teslamate
cd teslamate
git checkout amap-geocoder
```

