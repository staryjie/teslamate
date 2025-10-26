#!/usr/bin/env bash
# 构建 TeslaMate 和 Grafana 镜像
# 同时创建版本标签和 latest 标签

set -e

# 颜色输出
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 默认配置
DOCKER_REGISTRY="${DOCKER_REGISTRY:-staryjie}"
TESLAMATE_VERSION="${TESLAMATE_VERSION:-2.1.2-dev}"
GRAFANA_VERSION="${GRAFANA_VERSION:-12.1.1}"
BUILD_DATE=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
VCS_REF=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

# 函数：打印信息
log_info() {
  echo -e "${BLUE}[INFO]${NC} $*"
}

log_success() {
  echo -e "${GREEN}[✓]${NC} $*"
}

log_warning() {
  echo -e "${YELLOW}[WARNING]${NC} $*"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $*"
}

# 函数：显示帮助
show_help() {
  cat << EOF
使用方法: $0 [选项]

构建 TeslaMate 和 Grafana Docker 镜像

选项:
  -t VERSION          TeslaMate 版本号 (默认: 2.1.2-dev)
  -g VERSION          Grafana 版本号 (默认: 12.1.1)
  -r REGISTRY         Docker 镜像仓库 (默认: staryjie)
  --teslamate-only    仅构建 TeslaMate 镜像
  --grafana-only      仅构建 Grafana 镜像
  --no-latest         不创建 latest 标签
  --push              构建后推送到镜像仓库
  -h, --help          显示此帮助信息

环境变量:
  DOCKER_REGISTRY     Docker 镜像仓库
  TESLAMATE_VERSION   TeslaMate 版本号
  GRAFANA_VERSION     Grafana 版本号

示例:
  $0                                    # 使用默认版本构建所有镜像
  $0 -t 2.1.2-dev -g 12.1.1            # 指定版本构建
  $0 --teslamate-only --push            # 仅构建并推送 TeslaMate
  $0 -r myregistry -t 2.1.3 --push     # 使用自定义仓库

EOF
}

# 解析命令行参数
BUILD_TESLAMATE=true
BUILD_GRAFANA=true
TAG_LATEST=true
PUSH_IMAGES=false

while [[ $# -gt 0 ]]; do
  case $1 in
    -t)
      TESLAMATE_VERSION="$2"
      shift 2
      ;;
    -g)
      GRAFANA_VERSION="$2"
      shift 2
      ;;
    -r)
      DOCKER_REGISTRY="$2"
      shift 2
      ;;
    --teslamate-only)
      BUILD_GRAFANA=false
      shift
      ;;
    --grafana-only)
      BUILD_TESLAMATE=false
      shift
      ;;
    --no-latest)
      TAG_LATEST=false
      shift
      ;;
    --push)
      PUSH_IMAGES=true
      shift
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      log_error "未知选项: $1"
      show_help
      exit 1
      ;;
  esac
done

# 镜像名称
TESLAMATE_IMAGE="${DOCKER_REGISTRY}/teslamate"
GRAFANA_IMAGE="${DOCKER_REGISTRY}/teslamate-grafana"

# 显示构建信息
log_info "=========================================="
log_info "  TeslaMate Docker 镜像构建"
log_info "=========================================="
log_info "Docker 仓库:        ${DOCKER_REGISTRY}"
log_info "TeslaMate 版本:     ${TESLAMATE_VERSION}"
log_info "Grafana 版本:       ${GRAFANA_VERSION}"
log_info "构建日期:           ${BUILD_DATE}"
log_info "Git Commit:         ${VCS_REF}"
log_info "构建 TeslaMate:     ${BUILD_TESLAMATE}"
log_info "构建 Grafana:       ${BUILD_GRAFANA}"
log_info "创建 latest 标签:   ${TAG_LATEST}"
log_info "推送镜像:           ${PUSH_IMAGES}"
log_info "=========================================="
echo

# 函数：构建 TeslaMate 镜像
build_teslamate() {
  log_info "开始构建 TeslaMate 镜像..."
  
  docker build \
    --build-arg BUILD_DATE="${BUILD_DATE}" \
    --build-arg VCS_REF="${VCS_REF}" \
    -t "${TESLAMATE_IMAGE}:${TESLAMATE_VERSION}" \
    -f Dockerfile \
    .
  
  log_success "TeslaMate 镜像构建完成: ${TESLAMATE_IMAGE}:${TESLAMATE_VERSION}"
  
  if [[ "${TAG_LATEST}" == "true" ]]; then
    log_info "创建 latest 标签..."
    docker tag "${TESLAMATE_IMAGE}:${TESLAMATE_VERSION}" "${TESLAMATE_IMAGE}:latest"
    log_success "已创建标签: ${TESLAMATE_IMAGE}:latest"
  fi
  
  if [[ "${PUSH_IMAGES}" == "true" ]]; then
    log_info "推送 TeslaMate 镜像..."
    docker push "${TESLAMATE_IMAGE}:${TESLAMATE_VERSION}"
    [[ "${TAG_LATEST}" == "true" ]] && docker push "${TESLAMATE_IMAGE}:latest"
    log_success "TeslaMate 镜像推送完成"
  fi
}

# 函数：构建 Grafana 镜像
build_grafana() {
  log_info "开始构建 Grafana 镜像..."
  
  docker build \
    --build-arg BUILD_DATE="${BUILD_DATE}" \
    --build-arg VCS_REF="${VCS_REF}" \
    -t "${GRAFANA_IMAGE}:${GRAFANA_VERSION}" \
    -f grafana/Dockerfile \
    grafana/
  
  log_success "Grafana 镜像构建完成: ${GRAFANA_IMAGE}:${GRAFANA_VERSION}"
  
  if [[ "${TAG_LATEST}" == "true" ]]; then
    log_info "创建 latest 标签..."
    docker tag "${GRAFANA_IMAGE}:${GRAFANA_VERSION}" "${GRAFANA_IMAGE}:latest"
    log_success "已创建标签: ${GRAFANA_IMAGE}:latest"
  fi
  
  if [[ "${PUSH_IMAGES}" == "true" ]]; then
    log_info "推送 Grafana 镜像..."
    docker push "${GRAFANA_IMAGE}:${GRAFANA_VERSION}"
    [[ "${TAG_LATEST}" == "true" ]] && docker push "${GRAFANA_IMAGE}:latest"
    log_success "Grafana 镜像推送完成"
  fi
}

# 执行构建
if [[ "${BUILD_TESLAMATE}" == "true" ]]; then
  build_teslamate
  echo
fi

if [[ "${BUILD_GRAFANA}" == "true" ]]; then
  build_grafana
  echo
fi

# 显示构建结果
log_success "=========================================="
log_success "  构建完成！"
log_success "=========================================="

if [[ "${BUILD_TESLAMATE}" == "true" ]]; then
  log_success "TeslaMate 镜像:"
  log_success "  - ${TESLAMATE_IMAGE}:${TESLAMATE_VERSION}"
  [[ "${TAG_LATEST}" == "true" ]] && log_success "  - ${TESLAMATE_IMAGE}:latest"
fi

if [[ "${BUILD_GRAFANA}" == "true" ]]; then
  log_success "Grafana 镜像:"
  log_success "  - ${GRAFANA_IMAGE}:${GRAFANA_VERSION}"
  [[ "${TAG_LATEST}" == "true" ]] && log_success "  - ${GRAFANA_IMAGE}:latest"
fi

log_success "=========================================="

if [[ "${PUSH_IMAGES}" == "false" ]]; then
  echo
  log_info "提示: 使用 --push 选项可以将镜像推送到仓库"
fi

