# 安全更新与配置改进

> 2025年10月26日 - Docker Compose 配置安全性改进

## 📋 更新摘要

本次更新重点改进了 Docker Compose 配置的安全性，移除了所有硬编码的敏感信息，并完善了构建和部署流程。

---

## 🔒 安全改进

### 1. 移除硬编码敏感信息

**改进前：**
```yaml
# ❌ 敏感信息直接写在配置文件中
environment:
  DATABASE_PASS: test_password_123
  ENCRYPTION_KEY: test_encryption_key_32chars
  AMAP_API_KEY: 46054158a86ae9ca16a72dbf87d1a3b6
```

**改进后：**
```yaml
# ✅ 使用环境变量
environment:
  DATABASE_PASS: ${DATABASE_PASS}
  ENCRYPTION_KEY: ${ENCRYPTION_KEY}
  AMAP_API_KEY: ${AMAP_API_KEY}
```

### 2. 完善 .gitignore

新增忽略规则：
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

### 3. 环境变量示例文件

创建了两个示例文件：
- `.env.example` - 生产环境配置示例
- `.env.test.example` - 测试环境配置示例

**使用方法：**
```bash
# 复制示例文件
cp .env.example .env

# 编辑并填入真实值
vim .env
```

---

## 🏗️ 构建改进

### 1. 新增构建脚本

创建了 `scripts/build-images.sh` 脚本，支持：

- ✅ 自动构建镜像
- ✅ 同时创建版本标签和 latest 标签
- ✅ 灵活的版本控制
- ✅ 可选的镜像推送
- ✅ 多种构建模式

**使用示例：**
```bash
# 构建默认版本
./scripts/build-images.sh

# 指定版本构建
./scripts/build-images.sh -t 2.1.2-dev -g 12.1.1

# 构建并推送
./scripts/build-images.sh --push
```

### 2. 新增构建配置文件

`docker-compose.build.yml` - 专门用于构建镜像：

```bash
# 使用 Docker Compose 构建
docker compose -f docker-compose.build.yml build
```

### 3. 镜像标签策略

**构建输出：**
- `staryjie/teslamate:2.1.2-dev` (版本标签)
- `staryjie/teslamate:latest` (最新标签)
- `staryjie/teslamate-grafana:12.1.1` (版本标签)
- `staryjie/teslamate-grafana:latest` (最新标签)

**部署使用：**
```yaml
# docker-compose.yml 使用 latest 标签
services:
  teslamate:
    image: staryjie/teslamate:latest
  grafana:
    image: staryjie/teslamate-grafana:latest
```

---

## 📁 文件结构变化

### 新增文件

```
/data/Code/teslamate/
├── .env.example                    # 生产环境变量示例 ✨
├── .env.test.example               # 测试环境变量示例 ✨
├── docker-compose.yml              # 生产环境配置 ✨
├── docker-compose.build.yml        # 构建配置 ✨
├── docker-compose.test.yml         # 测试配置 (已更新)
├── DOCKER_COMPOSE_GUIDE.md         # 快速指南 ✨
├── SECURITY_UPDATE.md              # 本文档 ✨
├── scripts/
│   └── build-images.sh             # 构建脚本 ✨
└── docs/
    └── build/
        └── BUILD_AND_DEPLOY.md     # 详细部署指南 ✨
```

### 更新的文件

```
/data/Code/teslamate/
├── .gitignore                      # 新增安全规则
├── docker-compose.test.yml         # 移除硬编码敏感信息
└── docker-compose.example.yml      # 已存在（参考）
```

---

## 🚀 升级指南

### 对于现有用户

如果您已经在使用旧版本配置：

#### 1. 备份现有配置

```bash
# 备份当前的 docker-compose 文件
cp docker-compose.test.yml docker-compose.test.yml.backup
```

#### 2. 创建环境变量文件

```bash
# 复制示例文件
cp .env.example .env

# 填入您之前在 docker-compose 中使用的值
vim .env
```

**示例：**
```env
# 从旧配置中提取这些值
DATABASE_PASS=your_old_password
ENCRYPTION_KEY=your_old_encryption_key
AMAP_API_KEY=your_api_key
```

#### 3. 更新 Git 配置

```bash
# 拉取最新的 .gitignore
git pull origin amap-geocoder

# 确保 .env 文件不会被提交
git status  # 应该看到 .env 被忽略
```

#### 4. 测试新配置

```bash
# 使用新配置启动测试环境
docker compose -f docker-compose.test.yml up -d

# 检查服务状态
docker compose -f docker-compose.test.yml ps

# 查看日志确认正常
docker compose -f docker-compose.test.yml logs -f
```

### 对于新用户

直接按照 [快速指南](DOCKER_COMPOSE_GUIDE.md) 操作即可。

---

## ⚠️ 重要注意事项

### 1. 不要提交 .env 文件

```bash
# ❌ 错误 - 会泄露敏感信息
git add .env
git commit -m "Add config"

# ✅ 正确 - .env 应该被 .gitignore 忽略
git status
# On branch amap-geocoder
# Untracked files:
#   (use "git add <file>..." to include in what will be committed)
#     .env  <-- 这应该不会出现在 git status 中
```

### 2. 定期更换密码

建议至少每6个月更换一次：
- `DATABASE_PASS`
- `ENCRYPTION_KEY`

### 3. 保护 API Key

- 不要在公开的文档或 Issue 中包含真实的 API Key
- 如果 API Key 泄露，立即在高德地图控制台删除并重新生成

### 4. 备份策略

```bash
# 备份数据库（包含敏感数据，注意权限）
docker compose exec database pg_dump -U teslamate teslamate > backup.sql
chmod 600 backup.sql  # 限制文件权限

# 备份到安全位置
mv backup.sql /secure/backup/location/
```

---

## 📊 影响范围

### 用户影响

- **现有用户**：需要创建 `.env` 文件并迁移配置
- **新用户**：更安全、更规范的配置方式
- **所有用户**：配置文件不再包含敏感信息，可以安全地分享和提交

### 功能影响

- ✅ 无功能变化，仅配置方式改变
- ✅ 向后兼容（仍支持 `docker-compose.example.yml` 中的配置方式）
- ✅ 更灵活的环境变量配置

---

## 🔍 安全检查清单

在提交代码前，请确认：

- [ ] `.env` 文件未被添加到 Git
- [ ] 所有示例文件（`.env.example`）中不包含真实密码
- [ ] `docker-compose.yml` 中所有敏感信息使用环境变量
- [ ] `.gitignore` 包含 `.env*` 规则
- [ ] 备份文件（`.sql`, `.dump`）不在 Git 仓库中
- [ ] 文档中不包含真实的 API Key 或密码

---

## 📚 相关文档

- [Docker Compose 快速指南](DOCKER_COMPOSE_GUIDE.md)
- [构建与部署指南](docs/build/BUILD_AND_DEPLOY.md)
- [高德地图配置](docs/amap/GEOCODER_PROVIDERS.md)
- [Git 工作流程](docs/development/GIT_WORKFLOW.md)

---

## 📝 更新日志

### 2025-10-26

**安全改进：**
- 移除所有 Docker Compose 配置文件中的硬编码敏感信息
- 创建 `.env.example` 和 `.env.test.example` 示例文件
- 完善 `.gitignore` 规则，防止敏感文件被提交

**构建改进：**
- 新增 `scripts/build-images.sh` 构建脚本
- 新增 `docker-compose.build.yml` 构建配置
- 新增 `docker-compose.yml` 生产环境配置
- 实现自动化的版本标签和 latest 标签管理

**文档改进：**
- 新增 `DOCKER_COMPOSE_GUIDE.md` 快速指南
- 新增 `docs/build/BUILD_AND_DEPLOY.md` 详细部署指南
- 新增本安全更新文档

---

**感谢您的关注！如有疑问，请查看相关文档或提交 Issue。**

