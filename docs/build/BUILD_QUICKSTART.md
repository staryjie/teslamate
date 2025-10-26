# 🚀 镜像构建快速指南

## 📋 前置检查

```bash
# 确认环境
docker --version          # 需要 20.10+
docker compose version    # 需要 v2.0+
df -h                     # 至少5GB空间

# 确认分支
cd /data/Code/teslamate
git branch --show-current # 应显示: amap-geocoder
```

## ⚡ 方案1: 自动化脚本（推荐）

```bash
cd /data/Code/teslamate

# 一键构建和测试
./scripts/build-and-test.sh

# 等待完成后，浏览器访问测试:
# - TeslaMate: http://localhost:4000
# - Grafana: http://localhost:3000 (admin/admin)
```

就这么简单！✨

## 🔧 方案2: 手动构建

### 步骤1: 构建镜像（10-20分钟）

```bash
cd /data/Code/teslamate

# 构建TeslaMate
docker build -t teslamate-amap:test .

# 构建Grafana
docker build -t grafana-amap:test ./grafana

# 查看结果
docker images | grep amap
```

### 步骤2: 启动测试（30秒）

```bash
# 启动测试环境
docker compose -f docker-compose.test.yml up -d

# 等待启动
sleep 30

# 查看状态
docker compose -f docker-compose.test.yml ps
```

### 步骤3: 验证功能

**在浏览器中测试：**
- TeslaMate: http://localhost:4000
- Grafana: http://localhost:3000 (用户名: admin, 密码: admin)

**检查日志：**
```bash
# 查看所有日志
docker compose -f docker-compose.test.yml logs

# 检查错误
docker compose -f docker-compose.test.yml logs | grep -i error

# 检查地图配置
docker compose -f docker-compose.test.yml logs grafana | grep "Configuring map tiles"
```

### 步骤4: 停止测试

```bash
# 停止并清理
docker compose -f docker-compose.test.yml down
```

## 🧪 测试高德地图功能

### 1. 设置API Key

```bash
# 设置环境变量
export AMAP_API_KEY="your-api-key-here"

# 或创建 .env 文件
echo "AMAP_API_KEY=your-api-key-here" > .env
```

### 2. 修改测试配置

编辑 `docker-compose.test.yml`:

```yaml
services:
  teslamate:
    environment:
      GEOCODER_PROVIDER: dual      # 启用双模式
      AMAP_API_KEY: ${AMAP_API_KEY}
      
  grafana:
    environment:
      GRAFANA_MAP_TILE_PROVIDER: amap  # 启用高德瓦片
```

### 3. 重新启动测试

```bash
docker compose -f docker-compose.test.yml down
docker compose -f docker-compose.test.yml up -d

# 检查日志确认高德地图启用
docker compose -f docker-compose.test.yml logs | grep -i amap
```

## 🏷️ 版本标签

### 测试版本

```bash
# 默认使用 test 标签
docker build -t teslamate-amap:test .
```

### 正式版本

```bash
# 指定版本号
VERSION="2.2.0-amap.1"
docker build -t teslamate-amap:${VERSION} \
             -t teslamate-amap:amap-latest .
```

### 使用脚本指定版本

```bash
./scripts/build-and-test.sh --version 2.2.0-amap.1
```

## 📦 构建选项

### 无缓存构建

```bash
# 完全重新构建
docker build --no-cache -t teslamate-amap:test .

# 或使用脚本
./scripts/build-and-test.sh --no-cache
```

### 仅构建不测试

```bash
./scripts/build-and-test.sh --skip-test
```

### 仅测试不构建

```bash
./scripts/build-and-test.sh --skip-build
```

## 🚢 推送到Registry

### Docker Hub

```bash
# 登录
docker login

# 标记镜像
docker tag teslamate-amap:test your-username/teslamate-amap:latest

# 推送
docker push your-username/teslamate-amap:latest

# 或使用脚本
./scripts/build-and-test.sh --push --registry your-username
```

### 私有Registry

```bash
# 标记
docker tag teslamate-amap:test registry.example.com/teslamate-amap:latest

# 推送
docker push registry.example.com/teslamate-amap:latest
```

## 🔍 常见问题

### Q: 构建很慢怎么办？

A: 首次构建需要下载依赖，约10-20分钟。后续构建会使用缓存，快很多。

```bash
# 查看构建进度
docker build -t teslamate-amap:test . 2>&1 | tee build.log
```

### Q: 端口被占用？

A: 修改 `docker-compose.test.yml` 中的端口：

```yaml
ports:
  - "14000:4000"  # TeslaMate
  - "13000:3000"  # Grafana
```

### Q: 内存不足？

A: 增加Docker内存限制或清理磁盘空间：

```bash
# 清理未使用的镜像
docker system prune -a

# 查看空间占用
docker system df
```

### Q: 如何查看详细日志？

A: 使用 `--progress=plain` 选项：

```bash
docker build --progress=plain -t teslamate-amap:test . 2>&1 | tee build.log
```

## 📊 构建时间参考

| 步骤 | 首次 | 后续 |
|------|------|------|
| TeslaMate | 15分钟 | 3分钟 |
| Grafana | 2分钟 | 30秒 |
| 总计 | ~17分钟 | ~4分钟 |

## ✅ 快速检查清单

构建前：
- [ ] Docker版本 ≥ 20.10
- [ ] Docker Compose版本 ≥ 2.0
- [ ] 磁盘空间 ≥ 5GB
- [ ] 在 amap-geocoder 分支

构建：
- [ ] TeslaMate镜像构建成功
- [ ] Grafana镜像构建成功

测试：
- [ ] 测试环境启动成功
- [ ] TeslaMate可访问 (http://localhost:4000)
- [ ] Grafana可访问 (http://localhost:3000)
- [ ] 日志无严重错误
- [ ] 地图配置脚本执行成功

清理：
- [ ] 测试环境已停止
- [ ] 不需要的镜像已删除

## 🎯 典型工作流

### 开发测试

```bash
# 1. 修改代码
vim lib/teslamate/locations/geocoder_amap.ex

# 2. 快速构建测试
docker build -t teslamate-amap:dev .
docker compose -f docker-compose.test.yml up -d

# 3. 查看日志
docker compose -f docker-compose.test.yml logs -f

# 4. 停止
docker compose -f docker-compose.test.yml down
```

### 正式发布

```bash
# 1. 确认代码已提交
git status
git add .
git commit -m "feat: 添加新功能"

# 2. 构建正式版本
VERSION="2.2.0-amap.1"
./scripts/build-and-test.sh --version ${VERSION}

# 3. 推送镜像
docker push your-registry/teslamate-amap:${VERSION}

# 4. 创建Git标签
git tag -a v${VERSION} -m "Release ${VERSION}"
git push origin v${VERSION}
```

## 📖 详细文档

需要更多信息？查看：

- [BUILD_GUIDE.md](BUILD_GUIDE.md) - 完整构建指南
- [GEOCODER_PROVIDERS.md](GEOCODER_PROVIDERS.md) - 功能配置说明
- [docker-compose.test.yml](docker-compose.test.yml) - 测试配置文件

---

## 🚀 现在开始！

**最简单的方式：**

```bash
cd /data/Code/teslamate
./scripts/build-and-test.sh
```

**3分钟后即可在浏览器中看到效果！** ✨

有问题？查看 [BUILD_GUIDE.md](BUILD_GUIDE.md) 的故障排查部分。

