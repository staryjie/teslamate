# 🐳 Docker 镜像构建指南

## 📋 概述

本项目需要构建两个Docker镜像：
1. **TeslaMate主程序** - Elixir后端应用
2. **Grafana仪表板** - 包含自定义配置的Grafana

## ✅ 前置准备

### 1. 检查环境

```bash
# 检查Docker版本（推荐20.10+）
docker --version

# 检查Docker Compose版本（推荐v2.0+）
docker compose version

# 检查磁盘空间（至少需要5GB）
df -h

# 检查当前分支
git branch --show-current
# 应该显示: amap-geocoder
```

### 2. 确认工作区干净

```bash
cd /data/Code/teslamate

# 检查未提交的更改
git status

# 如果有更改，先提交
# git add .
# git commit -m "feat: 准备构建镜像"
```

### 3. 获取当前版本

```bash
# 查看VERSION文件
cat VERSION

# 或创建版本标签
git tag -a v2.2.0-amap.1 -m "基于TeslaMate v2.2.0，添加高德地图支持"
```

## 🏗️ 构建步骤

### 方案1: 快速构建（推荐用于测试）

```bash
cd /data/Code/teslamate

# 1. 构建TeslaMate主镜像
docker build -t teslamate-amap:test .

# 2. 构建Grafana镜像
docker build -t grafana-amap:test ./grafana

# 完成！查看镜像
docker images | grep amap
```

### 方案2: 完整构建（推荐用于生产）

```bash
cd /data/Code/teslamate

# 1. 定义版本号
VERSION="2.2.0-amap.1"
DATE=$(date +%Y%m%d)

# 2. 构建TeslaMate主镜像（多标签）
docker build \
  -t teslamate-amap:${VERSION} \
  -t teslamate-amap:amap-latest \
  -t teslamate-amap:${DATE} \
  .

# 3. 构建Grafana镜像（多标签）
docker build \
  -t grafana-amap:${VERSION} \
  -t grafana-amap:amap-latest \
  -t grafana-amap:${DATE} \
  ./grafana

# 4. 查看构建结果
docker images | grep amap
```

### 方案3: 多平台构建（推荐用于发布）

```bash
cd /data/Code/teslamate

# 1. 创建buildx builder（首次需要）
docker buildx create --name teslamate-builder --use

# 2. 多平台构建TeslaMate
docker buildx build \
  --platform linux/amd64,linux/arm64,linux/arm/v7 \
  -t your-registry/teslamate-amap:latest \
  --load \
  .

# 3. 多平台构建Grafana
docker buildx build \
  --platform linux/amd64,linux/arm64,linux/arm/v7 \
  -t your-registry/grafana-amap:latest \
  --load \
  ./grafana
```

## 🧪 测试镜像

### 测试1: 检查镜像信息

```bash
# 查看镜像大小和创建时间
docker images | grep amap

# 检查TeslaMate镜像详情
docker inspect teslamate-amap:test

# 检查Grafana镜像详情
docker inspect grafana-amap:test

# 查看镜像层
docker history teslamate-amap:test
docker history grafana-amap:test
```

### 测试2: 快速启动测试

创建测试用的 `docker-compose.test.yml`:

```yaml
services:
  teslamate:
    image: teslamate-amap:test
    environment:
      DATABASE_USER: teslamate
      DATABASE_PASS: test123
      DATABASE_NAME: teslamate
      DATABASE_HOST: database
      ENCRYPTION_KEY: testtesttest1234
      TZ: Asia/Shanghai
      
      # 测试高德地图配置
      GEOCODER_PROVIDER: osm  # 先用osm测试，不需要API Key
      
    ports:
      - "4000:4000"
    depends_on:
      - database

  database:
    image: postgres:17
    environment:
      POSTGRES_USER: teslamate
      POSTGRES_PASSWORD: test123
      POSTGRES_DB: teslamate
    tmpfs:
      - /var/lib/postgresql/data

  grafana:
    image: grafana-amap:test
    environment:
      DATABASE_USER: teslamate
      DATABASE_PASS: test123
      DATABASE_NAME: teslamate
      DATABASE_HOST: database
      
      # 测试地图瓦片配置
      GRAFANA_MAP_TILE_PROVIDER: osm  # 先用osm测试
      
    ports:
      - "3000:3000"
    depends_on:
      - database
```

启动测试：

```bash
# 1. 使用测试配置启动
docker compose -f docker-compose.test.yml up -d

# 2. 查看日志
docker compose -f docker-compose.test.yml logs -f

# 3. 等待启动（约30秒）
sleep 30

# 4. 检查服务状态
docker compose -f docker-compose.test.yml ps

# 5. 测试TeslaMate访问
curl -I http://localhost:4000
# 应该返回 HTTP/1.1 200 OK

# 6. 测试Grafana访问
curl -I http://localhost:3000
# 应该返回 HTTP/1.1 302 Found

# 7. 停止测试
docker compose -f docker-compose.test.yml down
```

### 测试3: 功能测试

```bash
# 启动服务
docker compose -f docker-compose.test.yml up -d

# 等待启动
echo "等待服务启动..."
sleep 30

# 在浏览器中测试:
# 1. TeslaMate: http://localhost:4000
# 2. Grafana: http://localhost:3000 (admin/admin)

# 检查TeslaMate日志是否有错误
docker compose -f docker-compose.test.yml logs teslamate | grep -i error

# 检查Grafana日志是否有错误
docker compose -f docker-compose.test.yml logs grafana | grep -i error

# 检查地图配置脚本是否运行
docker compose -f docker-compose.test.yml logs grafana | grep "Configuring map tiles"
```

### 测试4: 高德地图功能测试

创建 `docker-compose.amap-test.yml`:

```yaml
services:
  teslamate:
    image: teslamate-amap:test
    environment:
      DATABASE_USER: teslamate
      DATABASE_PASS: test123
      DATABASE_NAME: teslamate
      DATABASE_HOST: database
      ENCRYPTION_KEY: testtesttest1234
      TZ: Asia/Shanghai
      
      # 测试高德地图
      GEOCODER_PROVIDER: dual
      AMAP_API_KEY: ${AMAP_API_KEY}  # 从环境变量读取
      
    ports:
      - "4000:4000"
    depends_on:
      - database

  database:
    image: postgres:17
    environment:
      POSTGRES_USER: teslamate
      POSTGRES_PASSWORD: test123
      POSTGRES_DB: teslamate
    tmpfs:
      - /var/lib/postgresql/data

  grafana:
    image: grafana-amap:test
    environment:
      DATABASE_USER: teslamate
      DATABASE_PASS: test123
      DATABASE_NAME: teslamate
      DATABASE_HOST: database
      GRAFANA_MAP_TILE_PROVIDER: amap
      
    ports:
      - "3000:3000"
    depends_on:
      - database
```

运行测试：

```bash
# 设置API Key（如果有）
export AMAP_API_KEY="your-api-key-here"

# 启动
docker compose -f docker-compose.amap-test.yml up -d

# 查看日志，确认高德地图配置
docker compose -f docker-compose.amap-test.yml logs | grep -i amap

# 应该看到类似输出：
# teslamate  | Geocoder: Using Amap/OpenStreetMap (智能模式)
# grafana    | Using Amap public tile service

# 停止
docker compose -f docker-compose.amap-test.yml down
```

## 📦 镜像管理

### 查看镜像

```bash
# 查看所有amap相关镜像
docker images | grep amap

# 查看镜像大小
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" | grep amap
```

### 清理旧镜像

```bash
# 删除测试镜像
docker rmi teslamate-amap:test
docker rmi grafana-amap:test

# 清理悬挂镜像
docker image prune -f

# 清理所有未使用的镜像
docker image prune -a -f
```

### 导出镜像（备份或分享）

```bash
# 导出TeslaMate镜像
docker save teslamate-amap:test | gzip > teslamate-amap-test.tar.gz

# 导出Grafana镜像
docker save grafana-amap:test | gzip > grafana-amap-test.tar.gz

# 导入镜像
docker load < teslamate-amap-test.tar.gz
docker load < grafana-amap-test.tar.gz
```

## 🚀 推送到镜像仓库

### Docker Hub

```bash
# 1. 登录Docker Hub
docker login

# 2. 标记镜像
docker tag teslamate-amap:test your-username/teslamate-amap:latest
docker tag grafana-amap:test your-username/grafana-amap:latest

# 3. 推送镜像
docker push your-username/teslamate-amap:latest
docker push your-username/grafana-amap:latest
```

### 私有Registry

```bash
# 1. 登录私有Registry
docker login registry.example.com

# 2. 标记镜像
docker tag teslamate-amap:test registry.example.com/teslamate-amap:latest
docker tag grafana-amap:test registry.example.com/grafana-amap:latest

# 3. 推送镜像
docker push registry.example.com/teslamate-amap:latest
docker push registry.example.com/grafana-amap:latest
```

### 阿里云容器镜像服务

```bash
# 1. 登录阿里云Registry
docker login --username=your-aliyun-account registry.cn-hangzhou.aliyuncs.com

# 2. 标记镜像
docker tag teslamate-amap:test registry.cn-hangzhou.aliyuncs.com/your-namespace/teslamate-amap:latest
docker tag grafana-amap:test registry.cn-hangzhou.aliyuncs.com/your-namespace/grafana-amap:latest

# 3. 推送镜像
docker push registry.cn-hangzhou.aliyuncs.com/your-namespace/teslamate-amap:latest
docker push registry.cn-hangzhou.aliyuncs.com/your-namespace/grafana-amap:latest
```

## 🔍 故障排查

### 构建失败

```bash
# 查看详细构建日志
docker build --no-cache --progress=plain -t teslamate-amap:test . 2>&1 | tee build.log

# 检查磁盘空间
df -h

# 清理Docker构建缓存
docker builder prune -a -f

# 检查网络连接
ping -c 3 github.com
```

### 运行错误

```bash
# 查看容器日志
docker compose -f docker-compose.test.yml logs --tail=100

# 进入容器排查
docker compose -f docker-compose.test.yml exec teslamate sh

# 检查环境变量
docker compose -f docker-compose.test.yml config

# 检查端口占用
netstat -tlnp | grep -E '3000|4000'
```

### 地图功能问题

```bash
# 检查Grafana配置脚本执行
docker compose -f docker-compose.test.yml logs grafana | grep "configure-map-tiles"

# 检查Dashboard文件
docker compose -f docker-compose.test.yml exec grafana ls -la /dashboards/

# 手动测试配置脚本
docker compose -f docker-compose.test.yml exec grafana bash -c \
  "DASHBOARDS_DIR=/dashboards bash /usr/local/bin/configure-map-tiles.sh"
```

## 📊 构建时间参考

| 步骤 | 预计时间 | 说明 |
|------|---------|------|
| TeslaMate构建 | 10-20分钟 | 首次构建，需下载依赖 |
| Grafana构建 | 1-2分钟 | 基于现有镜像 |
| 后续构建 | 2-5分钟 | 使用缓存 |

## 🎯 完整测试检查清单

- [ ] Docker版本符合要求
- [ ] 磁盘空间充足
- [ ] 代码已提交
- [ ] 版本标签已创建
- [ ] TeslaMate镜像构建成功
- [ ] Grafana镜像构建成功
- [ ] 测试环境启动成功
- [ ] TeslaMate Web界面可访问
- [ ] Grafana界面可访问
- [ ] 日志无严重错误
- [ ] 地图配置脚本执行成功
- [ ] OSM地图功能正常（如测试）
- [ ] 高德地图功能正常（如配置）
- [ ] 测试环境清理完成

## 💡 最佳实践

1. **使用构建缓存** - 加速后续构建
2. **多阶段构建** - 已在Dockerfile中实现
3. **版本标签** - 使用语义化版本号
4. **测试环境** - 先在测试环境验证
5. **备份镜像** - 重要版本导出备份
6. **CI/CD** - 考虑使用GitHub Actions自动构建

## 🚦 下一步

构建测试完成后：

1. ✅ 更新 `docker-compose.yml` 使用新镜像
2. ✅ 推送镜像到Registry
3. ✅ 创建Git标签
4. ✅ 更新文档
5. ✅ 在生产环境部署

---

**准备好开始构建了吗？** 🚀

```bash
# 快速开始（3条命令）
cd /data/Code/teslamate
docker build -t teslamate-amap:test .
docker build -t grafana-amap:test ./grafana
```

