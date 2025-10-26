# TeslaMate Docker Compose 快速指南

> TeslaMate (Amap 增强版) Docker Compose 配置说明

## 📁 文件说明

### 配置文件

| 文件 | 用途 | 说明 |
|------|------|------|
| `docker-compose.yml` | 生产环境部署 | 使用 `latest` 标签的预构建镜像 |
| `docker-compose.build.yml` | 镜像构建 | 用于构建 Docker 镜像 |
| `docker-compose.test.yml` | 测试环境 | 独立的测试环境配置 |
| `docker-compose.example.yml` | 配置参考 | 示例配置文件 |

### 环境变量文件

| 文件 | 用途 | 版本控制 |
|------|------|---------|
| `.env.example` | 生产环境示例 | ✅ 已提交 |
| `.env.test.example` | 测试环境示例 | ✅ 已提交 |
| `.env` | 实际配置 | ❌ 已忽略 (包含敏感信息) |

### 脚本文件

| 脚本 | 用途 |
|------|------|
| `scripts/build-images.sh` | 构建并标记 Docker 镜像 |
| `scripts/build-and-test.sh` | 构建并测试镜像 |

---

## 🚀 快速开始

### 1️⃣ 使用预构建镜像（推荐）

```bash
# 1. 准备环境变量
cp .env.example .env
vim .env  # 修改敏感信息

# 2. 启动服务
docker compose up -d

# 3. 访问应用
# TeslaMate: http://localhost:4000
# Grafana:   http://localhost:3000
```

### 2️⃣ 构建自己的镜像

```bash
# 1. 构建镜像（创建版本标签和 latest 标签）
./scripts/build-images.sh

# 或指定版本
./scripts/build-images.sh -t 2.1.2-dev -g 12.1.1

# 2. 启动服务
docker compose up -d
```

### 3️⃣ 测试环境

```bash
# 1. 准备测试环境变量
cp .env.test.example .env
vim .env

# 2. 构建测试镜像
docker build -t teslamate-amap:test .
docker build -t grafana-amap:test grafana/

# 3. 启动测试环境
docker compose -f docker-compose.test.yml up -d

# 4. 访问测试环境
# TeslaMate: http://localhost:7000
# Grafana:   http://localhost:6500
```

---

## 🏗️ 构建镜像

### 使用构建脚本

```bash
# 构建所有镜像（默认版本）
./scripts/build-images.sh

# 指定版本
./scripts/build-images.sh -t 2.1.2-dev -g 12.1.1

# 仅构建 TeslaMate
./scripts/build-images.sh --teslamate-only

# 仅构建 Grafana
./scripts/build-images.sh --grafana-only

# 构建并推送
./scripts/build-images.sh --push

# 查看帮助
./scripts/build-images.sh --help
```

### 镜像标签说明

构建脚本会创建两个标签：

1. **版本标签**: `staryjie/teslamate:2.1.2-dev`
2. **Latest 标签**: `staryjie/teslamate:latest`

`docker-compose.yml` 使用 `latest` 标签，方便部署。

---

## ⚙️ 环境变量配置

### 必填变量

```env
# 数据库密码
DATABASE_PASS=your_secure_password

# 加密密钥（至少32字符）
ENCRYPTION_KEY=your_secure_encryption_key_32chars

# 高德地图 API Key（使用 amap 或 dual 模式时必需）
AMAP_API_KEY=your_amap_api_key
```

### 地理编码模式

```env
# 模式选择：osm | amap | dual
GEOCODER_PROVIDER=osm

# osm:  OpenStreetMap (全球，免费，无需 API Key)
# amap: 高德地图 (中国，需要 API Key)
# dual: 智能模式 (中国用高德，国外用 OSM，需要 API Key)
```

### Grafana 地图瓦片

```env
# 瓦片提供商：osm | amap
GRAFANA_MAP_TILE_PROVIDER=osm

# 注意：瓦片服务不需要 API Key
```

---

## 🔒 安全注意事项

### 已添加到 `.gitignore` 的文件

- `.env` - 生产环境变量（包含密码和 API Key）
- `.env.local` - 本地环境变量
- `.env.production` - 生产环境变量
- `.env.*.local` - 所有本地环境变量
- `*.sql` - 数据库备份文件
- `*.dump` - 数据库导出文件
- `/export/` - 导出目录
- `/exported_dashboards/` - 导出的仪表盘

### ⚠️ 重要提醒

1. **永远不要提交 `.env` 文件**
2. **定期更换密码和 API Key**
3. **备份数据库时注意权限**
4. **使用强密码（至少16字符）**

---

## 📊 端口配置

### 生产环境（docker-compose.yml）

| 服务 | 端口 | 说明 |
|------|------|------|
| TeslaMate | 4000 | Web 界面 |
| Grafana | 3000 | 仪表盘 |
| MQTT | 1883 | 消息服务 |

### 测试环境（docker-compose.test.yml）

| 服务 | 端口 | 说明 |
|------|------|------|
| TeslaMate | 7000 | 测试 Web 界面 |
| Grafana | 6500 | 测试仪表盘 |
| PostgreSQL | 6432 | 测试数据库 |
| MQTT | 6883 | 测试消息服务 |

---

## 🔧 常用命令

### 服务管理

```bash
# 启动服务
docker compose up -d

# 停止服务
docker compose down

# 重启服务
docker compose restart

# 查看状态
docker compose ps

# 查看日志
docker compose logs -f

# 查看特定服务日志
docker compose logs -f teslamate
docker compose logs -f grafana
```

### 数据管理

```bash
# 备份数据库
docker compose exec database pg_dump -U teslamate teslamate > backup.sql

# 恢复数据库
docker compose exec -T database psql -U teslamate -d teslamate < backup.sql

# 清理卷（会删除所有数据！）
docker compose down -v
```

### 镜像管理

```bash
# 拉取最新镜像
docker compose pull

# 查看镜像
docker images | grep teslamate

# 删除旧镜像
docker image prune
```

---

## 🐛 故障排查

### 容器无法启动

```bash
# 查看详细日志
docker compose logs teslamate

# 检查配置
docker compose config

# 验证环境变量
cat .env
```

### 数据库连接失败

```bash
# 检查数据库状态
docker compose ps database

# 测试数据库连接
docker compose exec database psql -U teslamate -c "\l"
```

### 高德地图不生效

```bash
# 检查环境变量
docker compose exec teslamate env | grep AMAP
docker compose exec teslamate env | grep GEOCODER

# 查看地理编码日志
docker compose logs teslamate | grep -i geocoder

# 查看 Grafana 地图配置日志
docker compose logs grafana | grep -i map
```

---

## 📚 详细文档

- **[完整构建部署指南](docs/build/BUILD_AND_DEPLOY.md)** - 详细的构建和部署说明
- **[快速构建指南](docs/build/BUILD_QUICKSTART.md)** - 快速构建步骤
- **[构建故障排查](docs/build/BUILD_TROUBLESHOOTING.md)** - 常见问题解决
- **[高德地图配置](docs/amap/GEOCODER_PROVIDERS.md)** - 地理编码配置详解
- **[Git 工作流程](docs/development/GIT_WORKFLOW.md)** - 开发流程说明

---

## 🌟 项目特色

### 相比官方版本的增强功能

1. **高德地图支持**
   - 三种地理编码模式（OSM / Amap / Dual）
   - 高德地图瓦片服务集成
   - 中国境内地址查询更准确

2. **灵活配置**
   - 环境变量配置
   - 运行时切换地图服务
   - 无需重新构建镜像

3. **中文优化**
   - Grafana 仪表盘中文化
   - 中文地址显示优化
   - 时区默认设置为中国

4. **安全增强**
   - 敏感信息环境变量化
   - 完善的 .gitignore 配置
   - 测试/生产环境隔离

---

## 📞 获取帮助

遇到问题？

1. 查看 [故障排查文档](docs/build/BUILD_TROUBLESHOOTING.md)
2. 检查环境变量配置
3. 查看容器日志
4. 提交 GitHub Issue

---

**祝使用愉快！🚗💨**

