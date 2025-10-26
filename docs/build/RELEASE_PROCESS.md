# 🚀 发布流程指南

## 📊 完整开发和发布流程

```
开发阶段 → 测试阶段 → 发布阶段 → 部署阶段
```

---

## 🔄 详细流程步骤

### 阶段1: 功能开发

```bash
# 1.1 从amap-geocoder创建feature分支
git checkout amap-geocoder
git pull origin amap-geocoder
git checkout -b feature/add-baidu-maps

# 1.2 开发功能
# ... 编写代码 ...

# 1.3 提交更改
git add .
git commit -m "feat: 添加百度地图支持"

# 1.4 (可选) 推送到远程备份
git push origin feature/add-baidu-maps
```

---

### 阶段2: 合并到稳定分支

```bash
# 2.1 切换到amap-geocoder
git checkout amap-geocoder

# 2.2 确保是最新版本
git pull origin amap-geocoder

# 2.3 合并feature分支（保留历史）
git merge feature/add-baidu-maps --no-ff

# 2.4 删除本地feature分支
git branch -d feature/add-baidu-maps

# 2.5 删除远程feature分支（如果推送过）
git push origin --delete feature/add-baidu-maps
git push gitlab --delete feature/add-baidu-maps
```

---

### 阶段3: 构建和测试

#### 3.1 确定版本号

版本号格式：`v<官方版本>-amap.<修订号>`

```bash
# 查看当前最新标签
git tag -l "v*-amap.*" | sort -V | tail -1

# 示例：
# 当前: v2.1.2-amap.3
# 新版本应该是: v2.1.2-amap.4

# 或者，如果同步了新的官方版本：
# 官方: v2.2.0
# 新版本应该是: v2.2.0-amap.1
```

#### 3.2 构建镜像

```bash
# 方案A: 快速测试版本
./scripts/build-and-test.sh

# 方案B: 正式发布版本（推荐）
VERSION="2.1.2-amap.4"
./scripts/build-and-test.sh --version ${VERSION}

# 方案C: 无缓存重新构建（确保干净）
./scripts/build-and-test.sh --version ${VERSION} --no-cache
```

**脚本会自动：**
1. ✅ 检查环境
2. ✅ 构建 `teslamate-amap:${VERSION}`
3. ✅ 构建 `grafana-amap:${VERSION}`
4. ✅ 启动测试环境
5. ✅ 验证功能
6. ✅ 等待你确认

#### 3.3 人工测试验证

测试环境启动后，在浏览器中测试：

```
✅ TeslaMate功能测试
   http://localhost:4000
   - 登录界面正常
   - 功能页面正常
   - 无明显错误

✅ Grafana Dashboard测试
   http://localhost:3000 (admin/admin)
   - Dashboard列表正常
   - 地图显示正常
   - 数据查询正常
```

#### 3.4 检查日志

```bash
# 查看所有日志
docker compose -f docker-compose.test.yml logs

# 查找错误
docker compose -f docker-compose.test.yml logs | grep -i error

# 检查高德地图配置（如果启用）
docker compose -f docker-compose.test.yml logs | grep -i amap
```

#### 3.5 停止测试环境

```bash
docker compose -f docker-compose.test.yml down
```

---

### 阶段4: 创建发布标签

```bash
# 4.1 创建Git标签
VERSION="2.1.2-amap.4"
git tag -a v${VERSION} -m "发布 ${VERSION}

新增功能:
- 添加百度地图支持
- 改进坐标转换精度

修复问题:
- 修复高德地图API超时问题

基于: TeslaMate v2.1.2
"

# 4.2 查看标签
git tag -l "v*-amap.*" | tail -5
git show v${VERSION}
```

---

### 阶段5: 推送到远程仓库

```bash
# 5.1 推送代码
./scripts/push-all.sh

# 5.2 推送标签
./scripts/push-all.sh --tags

# 或者手动推送
git push origin amap-geocoder
git push gitlab amap-geocoder
git push origin v${VERSION}
git push gitlab v${VERSION}
```

---

### 阶段6: 推送Docker镜像

#### 6.1 推送到Docker Hub

```bash
# 登录
docker login

# 标记镜像
VERSION="2.1.2-amap.4"
docker tag teslamate-amap:${VERSION} your-username/teslamate:${VERSION}
docker tag teslamate-amap:${VERSION} your-username/teslamate:amap-latest
docker tag grafana-amap:${VERSION} your-username/grafana:${VERSION}
docker tag grafana-amap:${VERSION} your-username/grafana:amap-latest

# 推送镜像
docker push your-username/teslamate:${VERSION}
docker push your-username/teslamate:amap-latest
docker push your-username/grafana:${VERSION}
docker push your-username/grafana:amap-latest
```

#### 6.2 推送到私有Registry

```bash
# 标记
REGISTRY="registry.example.com"
VERSION="2.1.2-amap.4"

docker tag teslamate-amap:${VERSION} ${REGISTRY}/teslamate:${VERSION}
docker tag grafana-amap:${VERSION} ${REGISTRY}/grafana:${VERSION}

# 推送
docker push ${REGISTRY}/teslamate:${VERSION}
docker push ${REGISTRY}/grafana:${VERSION}
```

---

### 阶段7: 生产部署

#### 7.1 更新docker-compose.yml

```yaml
services:
  teslamate:
    image: your-username/teslamate:2.1.2-amap.4
    # 或使用 amap-latest 自动跟随最新版本
    # image: your-username/teslamate:amap-latest
    
  grafana:
    image: your-username/grafana:2.1.2-amap.4
```

#### 7.2 拉取新镜像

```bash
# 在生产服务器上
docker compose pull
```

#### 7.3 重启服务

```bash
# 停止旧服务
docker compose down

# 启动新服务
docker compose up -d

# 查看日志
docker compose logs -f
```

#### 7.4 验证部署

```bash
# 检查容器状态
docker compose ps

# 检查服务健康
curl -I http://your-domain:4000
curl -I http://your-domain:3000

# 查看日志
docker compose logs --tail=100
```

---

## 🔄 快速命令参考

### 开发新功能

```bash
git checkout amap-geocoder
git checkout -b feature/new-feature
# ... 开发 ...
git commit -am "feat: 新功能"
git checkout amap-geocoder
git merge feature/new-feature --no-ff
git branch -d feature/new-feature
```

### 构建测试版本

```bash
./scripts/build-and-test.sh
```

### 构建发布版本

```bash
VERSION="2.1.2-amap.4"
./scripts/build-and-test.sh --version ${VERSION}
git tag -a v${VERSION} -m "Release ${VERSION}"
./scripts/push-all.sh
./scripts/push-all.sh --tags
```

### 推送镜像

```bash
docker tag teslamate-amap:${VERSION} your-username/teslamate:${VERSION}
docker push your-username/teslamate:${VERSION}
```

---

## 📋 发布前检查清单

### 代码检查
- [ ] 所有功能开发完成
- [ ] 代码已review
- [ ] 单元测试通过
- [ ] 集成测试通过
- [ ] 文档已更新

### 分支管理
- [ ] feature分支已合并到amap-geocoder
- [ ] feature分支已删除
- [ ] amap-geocoder分支是最新的
- [ ] 没有未提交的更改

### 构建测试
- [ ] 镜像构建成功
- [ ] TeslaMate服务正常
- [ ] Grafana服务正常
- [ ] 地图功能正常
- [ ] 日志无严重错误

### 版本管理
- [ ] 版本号已确定
- [ ] Git标签已创建
- [ ] 标签消息清晰明确
- [ ] 版本号符合规范

### 发布推送
- [ ] 代码已推送到所有远程
- [ ] 标签已推送到所有远程
- [ ] Docker镜像已推送到Registry
- [ ] latest标签已更新

### 部署验证
- [ ] 生产环境配置已更新
- [ ] 服务已重启
- [ ] 功能验证通过
- [ ] 监控正常

---

## 🎯 版本号规范

### 格式

```
v<官方版本>-amap.<修订号>
```

### 示例

```bash
v2.1.2-amap.1    # 基于官方v2.1.2的第1个amap版本
v2.1.2-amap.2    # 第2个版本（修复bug）
v2.1.2-amap.3    # 第3个版本（新增功能）
v2.2.0-amap.1    # 同步官方v2.2.0后的第1个版本
```

### 修订号递增规则

- **+1**: 小的bug修复
- **+1**: 小的功能改进
- **重置为1**: 同步了新的官方版本

---

## 🔍 故障排查

### 构建失败

```bash
# 查看详细日志
docker build --progress=plain --no-cache -t teslamate-amap:test . 2>&1 | tee build.log

# 检查磁盘空间
df -h

# 清理Docker缓存
docker builder prune -a -f
```

### 测试失败

```bash
# 查看详细日志
docker compose -f docker-compose.test.yml logs --tail=200

# 进入容器调试
docker compose -f docker-compose.test.yml exec teslamate sh

# 检查环境变量
docker compose -f docker-compose.test.yml config
```

### 推送失败

```bash
# 检查登录状态
docker login

# 检查镜像名称
docker images | grep amap

# 重新标记并推送
docker tag teslamate-amap:${VERSION} correct-name:${VERSION}
docker push correct-name:${VERSION}
```

---

## 📊 发布时间估算

| 阶段 | 时间 |
|------|------|
| 功能开发 | 根据功能复杂度 |
| 代码合并 | 5分钟 |
| 镜像构建 | 15-20分钟 |
| 功能测试 | 10-15分钟 |
| 创建标签 | 2分钟 |
| 推送代码 | 2分钟 |
| 推送镜像 | 5-10分钟 |
| 生产部署 | 5-10分钟 |
| **总计** | **约50-70分钟** |

（不包括开发时间）

---

## 💡 最佳实践

1. **小步快跑** - 频繁发布小版本，而不是积累大量功能后一次发布
2. **充分测试** - 每次发布前都要在测试环境完整验证
3. **版本标签** - 每个发布版本都要打Git标签
4. **保留历史** - 使用 `--no-ff` 合并，保留feature分支历史
5. **清理分支** - 及时删除已合并的feature分支
6. **文档更新** - 每次发布都更新CHANGELOG
7. **镜像备份** - 重要版本的镜像要导出备份
8. **渐进部署** - 先在测试环境验证，再部署到生产环境

---

## 📚 相关文档

- [BRANCH_STRATEGY.md](BRANCH_STRATEGY.md) - 分支管理策略
- [BUILD_GUIDE.md](BUILD_GUIDE.md) - 镜像构建详细指南
- [BUILD_QUICKSTART.md](BUILD_QUICKSTART.md) - 快速构建指南
- [scripts/README.md](scripts/README.md) - 自动化脚本说明

---

**祝发布顺利！** 🎉

