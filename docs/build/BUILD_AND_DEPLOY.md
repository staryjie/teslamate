# TeslaMate 构建与部署指南

本文档说明如何构建和部署 TeslaMate (Amap 增强版) Docker 镜像。

## 📋 目录

- [快速开始](#快速开始)
- [构建镜像](#构建镜像)
- [推送镜像](#推送镜像)
- [部署应用](#部署应用)
- [测试环境](#测试环境)

---

## 🚀 快速开始

### 1. 准备环境变量

```bash
# 复制环境变量示例文件
cp .env.example .env

# 编辑 .env 文件，填入实际配置
vim .env
```

**必须配置的变量：**
- `DATABASE_PASS`: 数据库密码
- `ENCRYPTION_KEY`: 加密密钥 (至少32字符)
- `AMAP_API_KEY`: 高德地图 API Key (如果使用 amap 或 dual 模式)

### 2. 启动应用

```bash
# 使用预构建镜像启动
docker compose up -d

# 查看运行状态
docker compose ps

# 查看日志
docker compose logs -f
```

### 3. 访问应用

- **TeslaMate Web 界面**: http://localhost:4000
- **Grafana 仪表盘**: http://localhost:3000

---

## 🔨 构建镜像

### 使用构建脚本（推荐）

```bash
# 构建所有镜像（使用默认版本）
./scripts/build-images.sh

# 指定版本构建
./scripts/build-images.sh -t 2.1.2-dev -g 12.1.1

# 仅构建 TeslaMate
./scripts/build-images.sh --teslamate-only

# 仅构建 Grafana
./scripts/build-images.sh --grafana-only

# 构建并推送到仓库
./scripts/build-images.sh --push

# 使用自定义仓库
./scripts/build-images.sh -r myregistry -t 2.1.3 --push
```

### 使用 Docker Compose

```bash
# 构建所有镜像
docker compose -f docker-compose.build.yml build

# 构建特定服务
docker compose -f docker-compose.build.yml build teslamate
docker compose -f docker-compose.build.yml build grafana

# 指定版本构建
VERSION=2.1.2-dev docker compose -f docker-compose.build.yml build teslamate
GRAFANA_VERSION=12.1.1 docker compose -f docker-compose.build.yml build grafana
```

### 手动构建

```bash
# 构建 TeslaMate 镜像
docker build -t staryjie/teslamate:2.1.2-dev -f Dockerfile .
docker tag staryjie/teslamate:2.1.2-dev staryjie/teslamate:latest

# 构建 Grafana 镜像
docker build -t staryjie/teslamate-grafana:12.1.1 -f grafana/Dockerfile grafana/
docker tag staryjie/teslamate-grafana:12.1.1 staryjie/teslamate-grafana:latest
```

---

## 📤 推送镜像

### 登录 Docker 仓库

```bash
# Docker Hub
docker login

# 其他仓库
docker login registry.example.com
```

### 推送镜像

```bash
# 使用构建脚本推送
./scripts/build-images.sh --push

# 手动推送
docker push staryjie/teslamate:2.1.2-dev
docker push staryjie/teslamate:latest
docker push staryjie/teslamate-grafana:12.1.1
docker push staryjie/teslamate-grafana:latest
```

---

## 🚢 部署应用

### 生产环境部署

1. **准备服务器**

```bash
# 安装 Docker 和 Docker Compose
curl -fsSL https://get.docker.com | sh
```

2. **上传配置文件**

```bash
# 将以下文件上传到服务器
- docker-compose.yml
- .env (根据 .env.example 创建)
```

3. **启动服务**

```bash
# 拉取镜像
docker compose pull

# 启动服务
docker compose up -d

# 查看状态
docker compose ps
docker compose logs -f
```

4. **配置反向代理（可选）**

使用 Nginx 或 Traefik 配置 HTTPS 和域名访问。

### 使用预构建镜像

`docker-compose.yml` 默认使用 `latest` 标签：

```yaml
services:
  teslamate:
    image: staryjie/teslamate:latest
    # ...
  
  grafana:
    image: staryjie/teslamate-grafana:latest
    # ...
```

### 使用特定版本

如需使用特定版本，修改 `docker-compose.yml`：

```yaml
services:
  teslamate:
    image: staryjie/teslamate:2.1.2-dev
    # ...
  
  grafana:
    image: staryjie/teslamate-grafana:12.1.1
    # ...
```

---

## 🧪 测试环境

### 使用测试配置

测试配置使用独立的网络和卷，不会影响生产环境。

```bash
# 1. 准备测试环境变量
cp .env.test.example .env

# 编辑 .env 文件
vim .env

# 2. 构建测试镜像（使用 test 标签）
docker build -t teslamate-amap:test .
docker build -t grafana-amap:test grafana/

# 3. 启动测试环境
docker compose -f docker-compose.test.yml up -d

# 4. 查看状态
docker compose -f docker-compose.test.yml ps

# 5. 查看日志
docker compose -f docker-compose.test.yml logs -f
```

### 测试端口

测试环境使用不同端口，避免冲突：

- **TeslaMate**: http://localhost:7000
- **Grafana**: http://localhost:6500
- **PostgreSQL**: localhost:6432
- **MQTT**: localhost:6883

### 清理测试环境

```bash
# 停止并删除容器
docker compose -f docker-compose.test.yml down

# 同时删除卷（会删除数据）
docker compose -f docker-compose.test.yml down -v

# 删除测试镜像
docker rmi teslamate-amap:test grafana-amap:test
```

---

## 📝 配置说明

### 地理编码配置

**三种模式：**

1. **OSM 模式** (默认)
   ```env
   GEOCODER_PROVIDER=osm
   ```
   - 使用 OpenStreetMap Nominatim
   - 全球可用，免费
   - 无需 API Key

2. **Amap 模式**
   ```env
   GEOCODER_PROVIDER=amap
   AMAP_API_KEY=your_api_key
   ```
   - 使用高德地图
   - 中国境内推荐
   - 需要 API Key

3. **Dual 模式**（智能）
   ```env
   GEOCODER_PROVIDER=dual
   AMAP_API_KEY=your_api_key
   ```
   - 中国境内使用高德地图
   - 国外使用 OpenStreetMap
   - 需要 API Key

### Grafana 地图瓦片配置

```env
# OpenStreetMap 瓦片（默认）
GRAFANA_MAP_TILE_PROVIDER=osm

# 高德地图瓦片（中国推荐）
GRAFANA_MAP_TILE_PROVIDER=amap
```

**注意**: 地图瓦片服务不需要 API Key。

---

## 🔧 故障排查

### 镜像构建失败

```bash
# 查看详细构建日志
docker build --no-cache --progress=plain -t teslamate-amap:test .

# 检查 Dockerfile
cat Dockerfile

# 检查磁盘空间
df -h
```

### 容器启动失败

```bash
# 查看容器日志
docker compose logs teslamate
docker compose logs grafana

# 检查环境变量
docker compose config

# 验证数据库连接
docker compose exec database psql -U teslamate -c "\l"
```

### 高德地图不生效

1. **检查 API Key**
   ```bash
   # 查看环境变量
   docker compose exec teslamate env | grep AMAP
   ```

2. **检查日志**
   ```bash
   docker compose logs teslamate | grep -i geocoder
   docker compose logs grafana | grep -i map
   ```

3. **验证坐标转换**
   - 确保 `GEOCODER_PROVIDER` 设置正确
   - 确保 `AMAP_API_KEY` 已配置

---

## 📚 相关文档

- [快速构建指南](BUILD_QUICKSTART.md)
- [详细构建指南](BUILD_GUIDE.md)
- [构建故障排查](BUILD_TROUBLESHOOTING.md)
- [发布流程](RELEASE_PROCESS.md)
- [高德地图配置](../amap/GEOCODER_PROVIDERS.md)

---

## 🆘 获取帮助

如遇问题，请：

1. 查看 [故障排查文档](BUILD_TROUBLESHOOTING.md)
2. 检查 [GitHub Issues](https://github.com/your-repo/teslamate/issues)
3. 提交新的 Issue 并附上详细日志

