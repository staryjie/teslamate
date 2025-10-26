#!/usr/bin/env bash

# Grafana entrypoint脚本
# 在Grafana启动前配置地图瓦片源

set -e

log_info() {
  echo "[Grafana Entrypoint] $*"
}

log_info "Configuring map tiles..."

# 运行地图瓦片配置脚本，处理所有dashboard目录
if [[ -f /usr/local/bin/configure-map-tiles.sh ]]; then
  for dashboard_dir in /dashboards /dashboards_internal /dashboards_reports; do
    if [[ -d "$dashboard_dir" ]]; then
      log_info "Configuring dashboards in $dashboard_dir"
      DASHBOARDS_DIR="$dashboard_dir" bash /usr/local/bin/configure-map-tiles.sh || {
        log_info "Warning: Failed to configure map tiles in $dashboard_dir, continuing..."
      }
    fi
  done
else
  log_info "Map tiles configuration script not found, using defaults"
fi

log_info "Starting Grafana..."

# 执行Grafana的原始entrypoint
exec /run.sh "$@"

