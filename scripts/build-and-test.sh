#!/bin/bash

# TeslaMate镜像构建和测试脚本
# 自动化构建和测试Docker镜像

set -e

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

log_step() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${GREEN}▶ $1${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# 显示帮助
show_help() {
    cat << EOF
TeslaMate镜像构建和测试脚本

用法: $0 [选项]

选项:
    --skip-build        跳过构建步骤，仅测试现有镜像
    --skip-test         跳过测试步骤，仅构建镜像
    --no-cache          构建时不使用缓存
    --push              构建后推送到Registry
    --registry URL      指定Registry URL
    --version VER       指定版本号（默认: test）
    -h, --help          显示此帮助信息

示例:
    $0                              # 构建并测试
    $0 --no-cache                   # 无缓存构建
    $0 --version 2.2.0-amap.1       # 指定版本
    $0 --skip-test                  # 仅构建
    $0 --push --registry myregistry # 构建并推送

EOF
    exit 0
}

# 解析参数
SKIP_BUILD=false
SKIP_TEST=false
NO_CACHE=""
PUSH_IMAGE=false
REGISTRY=""
VERSION="test"

while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-build)
            SKIP_BUILD=true
            shift
            ;;
        --skip-test)
            SKIP_TEST=true
            shift
            ;;
        --no-cache)
            NO_CACHE="--no-cache"
            shift
            ;;
        --push)
            PUSH_IMAGE=true
            shift
            ;;
        --registry)
            REGISTRY="$2"
            shift 2
            ;;
        --version)
            VERSION="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            ;;
        *)
            log_error "未知选项: $1"
            show_help
            ;;
    esac
done

# 开始
echo "╔════════════════════════════════════════════════════════╗"
echo "║          TeslaMate 镜像构建和测试                      ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# 检查前置条件
log_step "Step 1: 检查环境"

# 检查Docker
if ! command -v docker &> /dev/null; then
    log_error "Docker未安装"
    exit 1
fi
log_success "Docker: $(docker --version)"

# 检查Docker Compose
if ! docker compose version &> /dev/null; then
    log_error "Docker Compose未安装"
    exit 1
fi
log_success "Docker Compose: $(docker compose version)"

# 检查磁盘空间
AVAILABLE_SPACE=$(df -BG . | awk 'NR==2 {print $4}' | sed 's/G//')
if [ "$AVAILABLE_SPACE" -lt 5 ]; then
    log_warning "磁盘可用空间不足5GB，可能导致构建失败"
fi
log_info "可用磁盘空间: ${AVAILABLE_SPACE}GB"

# 检查当前分支
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
log_info "当前分支: $CURRENT_BRANCH"

# 检查工作区状态
if [[ -n $(git status -s 2>/dev/null) ]]; then
    log_warning "工作区有未提交的更改"
    git status -s
fi

# 构建镜像
if [ "$SKIP_BUILD" = false ]; then
    log_step "Step 2: 构建Docker镜像"
    
    BUILD_START=$(date +%s)
    
    # 构建TeslaMate
    log_info "构建TeslaMate镜像..."
    if docker build $NO_CACHE -t teslamate-amap:${VERSION} .; then
        log_success "TeslaMate镜像构建成功"
    else
        log_error "TeslaMate镜像构建失败"
        exit 1
    fi
    
    echo ""
    
    # 构建Grafana
    log_info "构建Grafana镜像..."
    if docker build $NO_CACHE -t grafana-amap:${VERSION} ./grafana; then
        log_success "Grafana镜像构建成功"
    else
        log_error "Grafana镜像构建失败"
        exit 1
    fi
    
    BUILD_END=$(date +%s)
    BUILD_TIME=$((BUILD_END - BUILD_START))
    
    echo ""
    log_success "所有镜像构建完成！耗时: ${BUILD_TIME}秒"
    
    # 显示镜像信息
    echo ""
    log_info "镜像列表:"
    docker images | grep -E "teslamate-amap|grafana-amap"
else
    log_info "跳过构建步骤"
fi

# 测试镜像
if [ "$SKIP_TEST" = false ]; then
    log_step "Step 3: 测试镜像"
    
    # 检查测试配置文件
    if [ ! -f "docker-compose.test.yml" ]; then
        log_error "测试配置文件不存在: docker-compose.test.yml"
        exit 1
    fi
    
    # 更新测试配置中的镜像版本
    log_info "更新测试配置..."
    sed -i "s/teslamate-amap:test/teslamate-amap:${VERSION}/g" docker-compose.test.yml
    sed -i "s/grafana-amap:test/grafana-amap:${VERSION}/g" docker-compose.test.yml
    
    # 停止旧的测试容器
    log_info "清理旧的测试容器..."
    docker compose -f docker-compose.test.yml down -v 2>/dev/null || true
    
    # 启动测试环境
    log_info "启动测试环境..."
    if docker compose -f docker-compose.test.yml up -d; then
        log_success "测试环境启动成功"
    else
        log_error "测试环境启动失败"
        docker compose -f docker-compose.test.yml logs
        exit 1
    fi
    
    # 等待服务启动
    log_info "等待服务启动（30秒）..."
    for i in {1..30}; do
        echo -n "."
        sleep 1
    done
    echo ""
    
    # 检查服务状态
    log_info "检查服务状态..."
    docker compose -f docker-compose.test.yml ps
    
    # 测试TeslaMate
    log_info "测试TeslaMate服务..."
    if curl -sf http://localhost:4000 > /dev/null; then
        log_success "TeslaMate服务正常"
    else
        log_error "TeslaMate服务无响应"
        docker compose -f docker-compose.test.yml logs teslamate
    fi
    
    # 测试Grafana
    log_info "测试Grafana服务..."
    if curl -sf http://localhost:3000 > /dev/null; then
        log_success "Grafana服务正常"
    else
        log_error "Grafana服务无响应"
        docker compose -f docker-compose.test.yml logs grafana
    fi
    
    # 检查日志中的错误
    log_info "检查服务日志..."
    ERROR_COUNT=$(docker compose -f docker-compose.test.yml logs | grep -i error | wc -l)
    if [ "$ERROR_COUNT" -eq 0 ]; then
        log_success "日志中无错误"
    else
        log_warning "日志中发现 $ERROR_COUNT 个错误"
        docker compose -f docker-compose.test.yml logs | grep -i error | head -10
    fi
    
    # 检查地图配置
    log_info "检查地图配置脚本..."
    if docker compose -f docker-compose.test.yml logs grafana | grep -q "Configuring map tiles"; then
        log_success "地图配置脚本已执行"
    else
        log_warning "地图配置脚本可能未执行"
    fi
    
    echo ""
    log_info "测试环境已启动，可以通过浏览器访问："
    echo "  - TeslaMate: http://localhost:4000"
    echo "  - Grafana: http://localhost:3000 (admin/admin)"
    echo ""
    
    read -p "是否停止测试环境？(y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        log_info "停止测试环境..."
        docker compose -f docker-compose.test.yml down
        log_success "测试环境已停止"
    else
        log_info "测试环境保持运行"
        log_info "停止命令: docker compose -f docker-compose.test.yml down"
    fi
else
    log_info "跳过测试步骤"
fi

# 推送镜像
if [ "$PUSH_IMAGE" = true ]; then
    log_step "Step 4: 推送镜像"
    
    if [ -z "$REGISTRY" ]; then
        log_error "未指定Registry URL"
        exit 1
    fi
    
    # 标记镜像
    log_info "标记镜像..."
    docker tag teslamate-amap:${VERSION} ${REGISTRY}/teslamate-amap:${VERSION}
    docker tag grafana-amap:${VERSION} ${REGISTRY}/grafana-amap:${VERSION}
    
    # 推送镜像
    log_info "推送TeslaMate镜像..."
    if docker push ${REGISTRY}/teslamate-amap:${VERSION}; then
        log_success "TeslaMate镜像推送成功"
    else
        log_error "TeslaMate镜像推送失败"
        exit 1
    fi
    
    log_info "推送Grafana镜像..."
    if docker push ${REGISTRY}/grafana-amap:${VERSION}; then
        log_success "Grafana镜像推送成功"
    else
        log_error "Grafana镜像推送失败"
        exit 1
    fi
fi

# 总结
echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║                  构建完成！                            ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

log_info "构建的镜像:"
docker images | grep -E "teslamate-amap|grafana-amap" | grep ${VERSION}

echo ""
log_info "下一步操作:"
echo "  1. 查看完整日志: docker compose -f docker-compose.test.yml logs"
echo "  2. 使用新镜像: 更新 docker-compose.yml"
echo "  3. 推送到Registry: $0 --push --registry your-registry"
echo "  4. 创建Git标签: git tag -a v${VERSION} -m 'Release ${VERSION}'"
echo ""

log_success "构建和测试流程完成！🎉"

exit 0

