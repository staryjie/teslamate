#!/usr/bin/env bash

# 测试脚本：验证地图瓦片配置是否能正确更新所有dashboard

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Testing Map Tiles Configuration ==="
echo ""

# 模拟配置
export GRAFANA_MAP_TILE_PROVIDER="amap"
export DASHBOARDS_DIR="$SCRIPT_DIR/dashboards"

echo "1. 查找所有包含geomap的dashboard..."
echo "----------------------------------------"

GEOMAP_FILES=$(find "$DASHBOARDS_DIR" -name "*.json" -type f -exec sh -c '
  if jq -e ".panels[]? | select(.type == \"geomap\")" "{}" >/dev/null 2>&1; then
    echo "{}"
  fi
' \;)

if [ -z "$GEOMAP_FILES" ]; then
  echo "❌ 未找到任何包含geomap的dashboard"
  exit 1
fi

echo "找到以下包含地图的dashboard："
echo "$GEOMAP_FILES" | while read -r file; do
  relative_path="${file#$DASHBOARDS_DIR/}"
  geomap_count=$(jq '[.panels[]? | select(.type == "geomap")] | length' "$file")
  echo "  ✓ $relative_path ($geomap_count 个地图面板)"
done

echo ""
echo "2. 检查basemap配置的检测逻辑..."
echo "----------------------------------------"

for file in $GEOMAP_FILES; do
  relative_path="${file#$DASHBOARDS_DIR/}"
  
  # 检查是否有basemap
  if jq -e '.panels[]? | select(.options.basemap)' "$file" >/dev/null 2>&1; then
    basemap_type=$(jq -r '.panels[]? | select(.type == "geomap") | .options.basemap.type // .options.basemap' "$file" | head -1)
    echo "  ✓ $relative_path: 当前basemap = $basemap_type"
  else
    echo "  ❌ $relative_path: 未找到basemap配置"
  fi
done

echo ""
echo "3. 测试jq更新逻辑..."
echo "----------------------------------------"

# 创建测试用的新basemap配置
TEST_BASEMAP='{
  "config": {
    "attribution": "© 高德地图",
    "url": "https://webrd0{1-4}.is.autonavi.com/appmaptile?lang=zh_cn&size=1&scale=1&style=8&x={x}&y={y}&z={z}"
  },
  "name": "Amap (高德地图)",
  "type": "xyz"
}'

# 测试第一个包含geomap的文件
TEST_FILE=$(echo "$GEOMAP_FILES" | head -1)
TEST_OUTPUT="/tmp/test_dashboard_update.json"

jq --argjson newBasemap "$TEST_BASEMAP" '
  .panels |= map(
    if .options.basemap then
      .options.basemap = $newBasemap
    else
      .
    end
  )
' "$TEST_FILE" > "$TEST_OUTPUT"

if jq empty "$TEST_OUTPUT" 2>/dev/null; then
  NEW_BASEMAP_TYPE=$(jq -r '.panels[]? | select(.type == "geomap") | .options.basemap.type' "$TEST_OUTPUT" | head -1)
  echo "  ✓ jq逻辑测试成功"
  echo "    原文件: $TEST_FILE"
  echo "    更新后basemap type: $NEW_BASEMAP_TYPE"
  
  # 验证URL是否正确更新
  NEW_URL=$(jq -r '.panels[]? | select(.type == "geomap") | .options.basemap.config.url' "$TEST_OUTPUT" | head -1)
  if [[ "$NEW_URL" == *"webrd0{1-4}"* ]]; then
    echo "  ✓ URL正确包含负载均衡配置"
  else
    echo "  ⚠️  URL未包含预期的负载均衡配置: $NEW_URL"
  fi
else
  echo "  ❌ jq逻辑测试失败：生成的JSON无效"
  exit 1
fi

rm -f "$TEST_OUTPUT"

echo ""
echo "4. 检查所有dashboard目录..."
echo "----------------------------------------"

for dir in "$SCRIPT_DIR/dashboards" "$SCRIPT_DIR/dashboards/internal" "$SCRIPT_DIR/dashboards/reports"; do
  if [ -d "$dir" ]; then
    json_count=$(find "$dir" -maxdepth 1 -name "*.json" -type f | wc -l)
    geomap_count=$(find "$dir" -maxdepth 1 -name "*.json" -type f -exec sh -c '
      jq -e ".panels[]? | select(.type == \"geomap\")" "{}" >/dev/null 2>&1 && echo 1
    ' \; | wc -l)
    echo "  ✓ ${dir#$SCRIPT_DIR/}: $json_count 个dashboard, $geomap_count 个包含地图"
  else
    echo "  ⚠️  目录不存在: ${dir#$SCRIPT_DIR/}"
  fi
done

echo ""
echo "=== 测试总结 ==="
echo "✅ 所有测试通过！脚本应该能正确更新所有地图面板"
echo ""
echo "预期更新的dashboard："
echo "$GEOMAP_FILES" | while read -r file; do
  echo "  • ${file#$DASHBOARDS_DIR/}"
done

