#!/usr/bin/env bash

# Grafana地图瓦片配置脚本
# 
# 此脚本在Grafana容器启动时运行，根据环境变量配置地图瓦片源
# 支持OpenStreetMap和高德地图（以及其他自定义瓦片服务）
#
# 环境变量:
#   GRAFANA_MAP_TILE_PROVIDER - 瓦片提供商 (osm|amap|custom)
#   AMAP_API_KEY - 高德地图API Key (当provider=amap时必需)
#   GRAFANA_MAP_TILE_URL - 自定义瓦片URL (当provider=custom时必需)

set -e

readonly DASHBOARDS_DIR="/etc/grafana/provisioning/dashboards"
readonly PROVIDER="${GRAFANA_MAP_TILE_PROVIDER:-osm}"
readonly AMAP_KEY="${AMAP_API_KEY:-}"

log_info() {
  echo "[INFO] $*"
}

log_warn() {
  echo "[WARN] $*" >&2
}

log_error() {
  echo "[ERROR] $*" >&2
}

# 获取瓦片配置
get_tile_config() {
  local provider=$1
  local api_key=$2
  
  case "$provider" in
    osm)
      # OpenStreetMap标准瓦片
      echo '{
        "config": {},
        "name": "OpenStreetMap",
        "type": "osm-standard"
      }'
      ;;
      
    amap)
      # 高德地图瓦片
      # 使用高德公开的瓦片服务，不需要API Key
      # 参考: http://lbs.amap.com/api/javascript-api/guide/abc/load
      
      # 注意：虽然我们接受AMAP_API_KEY参数以保持接口一致性，
      # 但实际的瓦片URL不需要key参数
      
      log_info "Using Amap public tile service (no API key required for tiles)"
      
      # 高德地图公开瓦片URL（已在Grafana中验证可用）
      # webrd0{1-4}: 负载均衡，可选择4个服务器之一
      # style=6: 卫星图, style=7: 路网+卫星, style=8: 标准地图
      echo '{
        "config": {
          "attribution": "© 高德地图",
          "url": "https://webrd0{1-4}.is.autonavi.com/appmaptile?lang=zh_cn&size=1&scale=1&style=8&x={x}&y={y}&z={z}"
        },
        "name": "Amap (高德地图)",
        "type": "xyz"
      }'
      ;;
      
    custom)
      # 自定义瓦片URL
      local custom_url="${GRAFANA_MAP_TILE_URL:-}"
      if [[ -z "$custom_url" ]]; then
        log_error "GRAFANA_MAP_TILE_URL is required when GRAFANA_MAP_TILE_PROVIDER=custom"
        log_error "Falling back to OpenStreetMap"
        get_tile_config "osm" ""
        return
      fi
      
      echo "{
        \"config\": {
          \"url\": \"${custom_url}\"
        },
        \"name\": \"Custom Tile Server\",
        \"type\": \"xyz\"
      }"
      ;;
      
    *)
      log_warn "Unknown map tile provider: $provider, using OpenStreetMap"
      get_tile_config "osm" ""
      ;;
  esac
}

# 更新dashboard中的basemap配置
update_dashboard_basemap() {
  local dashboard_file=$1
  local tile_config=$2
  
  # 检查文件是否存在且可读
  if [[ ! -f "$dashboard_file" ]]; then
    log_warn "Dashboard file not found: $dashboard_file"
    return 1
  fi
  
  # 检查是否包含basemap配置
  if ! jq -e '.panels[]? | select(.options.basemap)' "$dashboard_file" >/dev/null 2>&1; then
    # log_info "No basemap configuration found in $(basename "$dashboard_file"), skipping"
    return 0
  fi
  
  log_info "Updating basemap in $(basename "$dashboard_file")..."
  
  # 创建临时文件
  local temp_file
  temp_file=$(mktemp)
  
  # 使用jq更新所有包含basemap的panel
  jq --argjson newBasemap "$tile_config" '
    .panels |= map(
      if .options.basemap then
        .options.basemap = $newBasemap
      else
        .
      end
    )
  ' "$dashboard_file" > "$temp_file"
  
  # 验证JSON格式
  if jq empty "$temp_file" 2>/dev/null; then
    mv "$temp_file" "$dashboard_file"
    log_info "Successfully updated $(basename "$dashboard_file")"
  else
    log_error "Failed to update $(basename "$dashboard_file"): Invalid JSON generated"
    rm -f "$temp_file"
    return 1
  fi
}

main() {
  log_info "=== Grafana Map Tiles Configuration ==="
  log_info "Provider: $PROVIDER"
  
  # 检查dashboards目录是否存在
  if [[ ! -d "$DASHBOARDS_DIR" ]]; then
    log_warn "Dashboards directory not found: $DASHBOARDS_DIR"
    log_warn "If running standalone, set DASHBOARDS_DIR environment variable"
    # 尝试使用当前目录
    DASHBOARDS_DIR="./dashboards"
    if [[ ! -d "$DASHBOARDS_DIR" ]]; then
      log_error "Cannot find dashboards directory"
      exit 1
    fi
  fi
  
  # 获取瓦片配置
  local tile_config
  tile_config=$(get_tile_config "$PROVIDER" "$AMAP_KEY")
  
  log_info "Tile configuration:"
  echo "$tile_config" | jq '.'
  
  # 查找并更新所有dashboard文件
  local updated_count=0
  local failed_count=0
  
  find "$DASHBOARDS_DIR" -type f -name "*.json" | while read -r dashboard_file; do
    if update_dashboard_basemap "$dashboard_file" "$tile_config"; then
      ((updated_count++)) || true
    else
      ((failed_count++)) || true
    fi
  done
  
  log_info "=== Configuration Complete ==="
  log_info "Updated dashboards: $updated_count"
  [[ $failed_count -gt 0 ]] && log_warn "Failed updates: $failed_count"
  
  exit 0
}

# 仅当直接执行时运行main
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi

