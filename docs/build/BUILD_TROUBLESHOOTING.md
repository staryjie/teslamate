# 🔧 构建故障排查指南

## 🆘 常见构建错误及解决方案

---

## ❌ 错误1: 语言包下载失败

### 错误信息

```
[error] Timeout downloading from https://raw.githubusercontent.com/.../ca.json
[error] Unable to downloaded locale :ca version v2.42.0. timeout.
** (RuntimeError) The locale file for :ca was not found.
```

### 原因

- GitHub语言包文件下载超时（网络问题）
- 编译时尝试使用未下载的语言包

### 解决方案 ✅

**已在 Dockerfile 中修复：**

```dockerfile
# 修复前
RUN mix compile

# 修复后
RUN SKIP_LOCALE_DOWNLOAD=true mix compile
```

这会跳过外部语言包下载，使用内置语言包。

### 验证修复

```bash
# 清除构建缓存
docker builder prune -f

# 重新构建
docker build -t teslamate-amap:test .
```

---

## ❌ 错误2: 磁盘空间不足

### 错误信息

```
ERROR: failed to build: write /var/lib/docker/...: no space left on device
```

### 检查磁盘空间

```bash
df -h
```

### 解决方案

```bash
# 1. 清理Docker缓存
docker system prune -a -f

# 2. 清理旧镜像
docker image prune -a

# 3. 清理悬挂的卷
docker volume prune -f

# 4. 清理构建缓存
docker builder prune -a -f

# 查看释放的空间
df -h
```

---

## ❌ 错误3: 网络超时

### 错误信息

```
ERROR: failed to solve: failed to fetch ...
```

### 解决方案

#### 方案A: 重试构建

```bash
# 直接重试
docker build -t teslamate-amap:test .
```

#### 方案B: 使用国内镜像源

创建或编辑 `/etc/docker/daemon.json`：

```json
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://registry.docker-cn.com"
  ]
}
```

重启Docker：
```bash
sudo systemctl restart docker
```

#### 方案C: 增加超时时间

在Dockerfile中设置：
```dockerfile
ENV HTTP_TIMEOUT=300
```

---

## ❌ 错误4: 依赖版本冲突

### 错误信息

```
** (Mix) Dependency resolution failed
```

### 解决方案

```bash
# 清除mix依赖缓存
rm -rf _build deps

# 无缓存重新构建
docker build --no-cache -t teslamate-amap:test .
```

---

## ❌ 错误5: Node.js构建失败

### 错误信息

```
npm ERR! code ELIFECYCLE
npm ERR! errno 1
```

### 解决方案

```bash
# 清除npm缓存
rm -rf assets/node_modules

# 无缓存重新构建
docker build --no-cache -t teslamate-amap:test .
```

---

## ❌ 错误6: Elixir编译错误

### 错误信息

```
** (CompileError) lib/xxx.ex:10: undefined function
```

### 检查代码

1. 检查语法错误
2. 检查函数名拼写
3. 检查模块导入

### 解决方案

```bash
# 查看完整错误日志
docker build --progress=plain --no-cache -t teslamate-amap:test . 2>&1 | tee build.log

# 搜索错误行
grep "CompileError" build.log
```

---

## ❌ 错误7: 权限问题

### 错误信息

```
ERROR: failed to build: failed to compute cache key: permission denied
```

### 解决方案

```bash
# 方案A: 添加当前用户到docker组
sudo usermod -aG docker $USER
newgrp docker

# 方案B: 使用sudo
sudo docker build -t teslamate-amap:test .

# 方案C: 修复文件权限
sudo chown -R $USER:$USER .
```

---

## 📊 调试技巧

### 1. 查看详细构建日志

```bash
docker build --progress=plain --no-cache -t teslamate-amap:test . 2>&1 | tee build.log
```

### 2. 在失败的步骤暂停

修改Dockerfile，在失败的步骤前添加：

```dockerfile
# 添加调试步骤
RUN echo "About to run problematic command..."
RUN ls -la
RUN env | sort

# 原来的命令
RUN mix compile
```

### 3. 进入构建容器调试

```bash
# 找到最后成功的层
docker images -a

# 运行该层
docker run -it <image_id> /bin/bash

# 手动执行失败的命令
mix compile
```

### 4. 检查网络连接

```dockerfile
# 在Dockerfile中添加测试
RUN ping -c 3 github.com || true
RUN curl -I https://github.com || true
```

---

## 🔍 构建阶段检查清单

### 构建前检查

- [ ] Docker版本 >= 20.10
- [ ] 磁盘空间 >= 5GB
- [ ] 网络连接正常
- [ ] 代码已提交
- [ ] 在正确的分支

### 构建中监控

```bash
# 另开一个终端，监控系统资源
watch -n 1 'df -h; echo ""; docker system df'
```

### 构建后验证

```bash
# 检查镜像
docker images | grep amap

# 检查镜像层
docker history teslamate-amap:test

# 测试运行
docker run --rm teslamate-amap:test bin/teslamate version
```

---

## 🚀 快速修复命令

### 完全清理重建

```bash
# 清理一切
docker system prune -a -f
docker builder prune -a -f
docker volume prune -f

# 重新构建
docker build --no-cache -t teslamate-amap:test .
```

### 保存构建日志

```bash
# 构建并保存日志
docker build --progress=plain --no-cache \
  -t teslamate-amap:test . 2>&1 | tee build-$(date +%Y%m%d-%H%M%S).log
```

---

## 📞 获取帮助

### 1. 查看日志

```bash
# 保存完整日志
docker build --progress=plain --no-cache -t teslamate-amap:test . 2>&1 > build.log

# 查找关键错误
grep -i "error\|failed" build.log
```

### 2. 检查系统信息

```bash
# 创建诊断报告
cat << EOF > diagnostic.txt
Docker版本: $(docker --version)
Docker Compose版本: $(docker compose version)
磁盘空间: $(df -h | grep -E '^/dev')
内存: $(free -h | grep Mem)
当前分支: $(git branch --show-current)
最新提交: $(git log -1 --oneline)
EOF

cat diagnostic.txt
```

### 3. 搜索类似问题

- TeslaMate GitHub Issues
- Docker Forums
- Stack Overflow

---

## 💡 最佳实践

### 1. 使用构建缓存

```bash
# 首次构建（慢）
docker build -t teslamate-amap:test .

# 后续构建（快，使用缓存）
docker build -t teslamate-amap:test .

# 仅在必要时清除缓存
docker build --no-cache -t teslamate-amap:test .
```

### 2. 分阶段测试

```bash
# 只构建到特定阶段
docker build --target builder -t test-builder .
```

### 3. 多次构建策略

```bash
# 第1次：让构建跑完，即使慢
docker build -t teslamate-amap:test .

# 第2次：使用缓存，很快
docker build -t teslamate-amap:test .

# 第3次：修改代码后，只重建更改的部分
docker build -t teslamate-amap:test .
```

### 4. 定期清理

```bash
# 每周清理一次
docker system prune -a --volumes -f
```

---

## 🎯 特定错误速查

| 错误关键词 | 可能原因 | 快速修复 |
|-----------|---------|---------|
| `no space` | 磁盘满 | `docker system prune -a -f` |
| `timeout` | 网络慢 | 重试或使用镜像源 |
| `locale` | 语言包 | 已在Dockerfile修复 |
| `permission denied` | 权限 | `sudo` 或加入docker组 |
| `dependency` | 依赖冲突 | `--no-cache` 重建 |
| `CompileError` | 代码错误 | 检查代码语法 |
| `npm ERR!` | Node依赖 | 清除node_modules |

---

## ✅ 本次修复总结

### 问题

语言包 `:ca` 下载超时，导致编译失败。

### 解决

在 `Dockerfile` 第43行添加 `SKIP_LOCALE_DOWNLOAD=true`：

```dockerfile
# 修复前
RUN mix compile

# 修复后  
RUN SKIP_LOCALE_DOWNLOAD=true mix compile
```

### 现在可以

```bash
# 清除缓存
docker builder prune -f

# 重新构建
docker build -t teslamate-amap:test .

# 或使用脚本
./scripts/build-and-test.sh
```

---

**遇到其他问题？查看上面的解决方案或保存日志寻求帮助！** 🔧

