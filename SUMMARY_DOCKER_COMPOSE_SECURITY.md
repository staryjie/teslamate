# Docker Compose 配置安全更新总结

## ✅ 已完成的任务

### 1. 移除敏感信息 ✓

- [x] 清理 `docker-compose.test.yml` 中的硬编码密码和 API Key
- [x] 所有敏感信息改为环境变量引用
- [x] 创建示例配置文件

### 2. 环境变量配置 ✓

**创建的文件：**
- `.env.example` - 生产环境变量示例（2.1 KB）
- `.env.test.example` - 测试环境变量示例（971 B）

**配置的敏感变量：**
- `DATABASE_PASS` - 数据库密码
- `ENCRYPTION_KEY` - 加密密钥
- `AMAP_API_KEY` - 高德地图 API Key

### 3. 更新 .gitignore ✓

**新增规则：**
```gitignore
# 环境变量文件
.env
.env.local
.env.production
.env.*.local

# 数据导出
/export/
/exported_dashboards/

# 数据库备份
*.sql
*.dump
*.backup
```

### 4. Docker 镜像构建配置 ✓

**创建的配置：**

1. **docker-compose.yml** (2.4 KB)
   - 生产环境部署配置
   - 使用镜像：`staryjie/teslamate:latest`
   - 使用镜像：`staryjie/teslamate-grafana:latest`

2. **docker-compose.build.yml** (1.5 KB)
   - 构建配置文件
   - 构建版本：`staryjie/teslamate:2.1.2-dev`
   - 构建版本：`staryjie/teslamate-grafana:12.1.1`

3. **scripts/build-images.sh** (5.8 KB, 可执行)
   - 自动化构建脚本
   - 支持版本标签和 latest 标签
   - 支持推送到 Docker Hub

**构建命令：**
```bash
# 构建镜像（创建版本标签 + latest 标签）
./scripts/build-images.sh

# 指定版本
./scripts/build-images.sh -t 2.1.2-dev -g 12.1.1

# 构建并推送
./scripts/build-images.sh --push
```

**生成的镜像：**
- `staryjie/teslamate:2.1.2-dev` + `staryjie/teslamate:latest`
- `staryjie/teslamate-grafana:12.1.1` + `staryjie/teslamate-grafana:latest`

### 5. 文档更新 ✓

**新增文档：**
1. `DOCKER_COMPOSE_GUIDE.md` (6.8 KB) - 快速使用指南
2. `docs/build/BUILD_AND_DEPLOY.md` (6.7 KB) - 详细部署指南
3. `SECURITY_UPDATE.md` (本文件的详细版) - 安全更新说明

---

## 📊 文件对比

### 配置文件

| 文件 | 用途 | 镜像标签 | 敏感信息 |
|------|------|---------|---------|
| `docker-compose.yml` | 生产部署 | `:latest` | ✅ 环境变量 |
| `docker-compose.build.yml` | 构建镜像 | `:2.1.2-dev`, `:12.1.1` | N/A |
| `docker-compose.test.yml` | 测试环境 | `:test` | ✅ 环境变量 |
| `docker-compose.example.yml` | 参考示例 | 各种 | 示例值 |

### 环境变量文件

| 文件 | 状态 | 说明 |
|------|------|------|
| `.env.example` | ✅ 提交 | 生产环境示例（不含真实密码）|
| `.env.test.example` | ✅ 提交 | 测试环境示例（不含真实密码）|
| `.env` | ❌ 忽略 | 实际配置（包含真实密码）|

---

## 🚀 使用方法

### 方法 1: 使用预构建镜像（推荐）

```bash
# 1. 准备环境变量
cp .env.example .env
vim .env  # 填入真实密码和 API Key

# 2. 启动服务
docker compose up -d

# 使用的镜像：
# - staryjie/teslamate:latest
# - staryjie/teslamate-grafana:latest
```

### 方法 2: 构建自己的镜像

```bash
# 1. 构建镜像
./scripts/build-images.sh

# 生成镜像：
# - staryjie/teslamate:2.1.2-dev (版本标签)
# - staryjie/teslamate:latest (latest 标签)
# - staryjie/teslamate-grafana:12.1.1 (版本标签)
# - staryjie/teslamate-grafana:latest (latest 标签)

# 2. 启动服务
docker compose up -d
```

### 方法 3: 测试环境

```bash
# 1. 准备测试环境变量
cp .env.test.example .env
vim .env

# 2. 构建测试镜像
docker build -t teslamate-amap:test .
docker build -t grafana-amap:test grafana/

# 3. 启动测试环境
docker compose -f docker-compose.test.yml up -d
```

---

## ⚠️ 安全提醒

### ❌ 不要做的事情

```bash
# ❌ 不要提交 .env 文件
git add .env  # 错误！

# ❌ 不要在文档中包含真实 API Key
AMAP_API_KEY=46054158a86ae9ca16a72dbf87d1a3b6  # 错误！

# ❌ 不要在 docker-compose 中硬编码密码
DATABASE_PASS: test_password_123  # 错误！
```

### ✅ 应该做的事情

```bash
# ✅ 使用环境变量
DATABASE_PASS: ${DATABASE_PASS}

# ✅ 使用示例值
AMAP_API_KEY=your_amap_api_key_here

# ✅ 保护备份文件
chmod 600 backup.sql
```

---

## 📋 检查清单

部署前请确认：

- [ ] 已创建 `.env` 文件（从 `.env.example` 复制）
- [ ] `.env` 文件中填入了真实的密码和 API Key
- [ ] `.env` 文件未被添加到 Git（运行 `git status` 验证）
- [ ] `docker-compose.yml` 中所有敏感信息使用 `${变量}` 形式
- [ ] 已阅读 [DOCKER_COMPOSE_GUIDE.md](DOCKER_COMPOSE_GUIDE.md)
- [ ] 测试环境和生产环境使用不同的密码

---

## 🎯 快速验证

```bash
# 1. 验证 .gitignore
git status | grep ".env"  # 应该不显示 .env 文件

# 2. 验证环境变量
docker compose config | grep -i "pass\|key\|encryption"
# 应该看到 ${变量名}，而非明文密码

# 3. 验证镜像标签
grep "image:" docker-compose.yml
# 应该显示：
# - staryjie/teslamate:latest
# - staryjie/teslamate-grafana:latest

# 4. 测试构建
./scripts/build-images.sh --help
# 应该显示帮助信息
```

---

## 📞 获取帮助

详细文档：
- 📖 [Docker Compose 快速指南](DOCKER_COMPOSE_GUIDE.md)
- 🚀 [构建与部署指南](docs/build/BUILD_AND_DEPLOY.md)
- 🔒 [安全更新详情](SECURITY_UPDATE.md)

遇到问题？
1. 查看 [故障排查文档](docs/build/BUILD_TROUBLESHOOTING.md)
2. 检查容器日志：`docker compose logs -f`
3. 提交 GitHub Issue

---

**更新完成！现在您的配置更安全、更规范了。🎉**
