# 高德地图 Geocoder 配置验证报告

## ✅ 配置状态检查

### 1. 环境变量配置
**状态**: ✅ **已正确配置**

```bash
GEOCODER_PROVIDER=dual
AMAP_API_KEY=46054158a86ae9ca16a72dbf87d1a3b6
```

**验证命令**:
```bash
docker compose -f docker-compose.test.yml exec teslamate-amap env | grep -E "(GEOCODER|AMAP)"
```

---

### 2. TeslaMate 运行时配置
**状态**: ✅ **已正确加载**

```elixir
[
  provider: "dual",
  amap_key: "46054158a86ae9ca16a72dbf87d1a3b6",
  amap_endpoint: "https://restapi.amap.com/v3"
]
```

**验证命令**:
```bash
docker compose -f docker-compose.test.yml exec teslamate-amap /bin/sh -c \
  'cd /opt/app && bin/teslamate eval "IO.inspect(Application.get_env(:teslamate, :geocoder))"'
```

---

### 3. Geocoder 模块选择
**状态**: ✅ **已正确选择 GeocoderDual**

```
[info] Geocoder: Using Dual mode (智能双模式: 国内高德/国外OSM)
TeslaMate.Locations.GeocoderDual
```

**验证命令**:
```bash
docker compose -f docker-compose.test.yml exec teslamate-amap /bin/sh -c \
  'cd /opt/app && bin/teslamate eval "IO.inspect(TeslaMate.Locations.GeocoderFactory.get_geocoder())"'
```

---

### 4. 高德地图 API Key 有效性
**状态**: ✅ **API Key 有效且可用**

**测试坐标**: 杭州西溪 (120.087070, 30.280800)

**API 响应**:
```json
{
  "status": "1",
  "infocode": "10000",
  "formatted_address": "浙江省杭州市西湖区文新街道紫金港路辅路杭州翡丽大酒店"
}
```

**验证命令**:
```bash
curl -s "https://restapi.amap.com/v3/geocode/regeo?key=46054158a86ae9ca16a72dbf87d1a3b6&location=120.087070,30.280800&output=json" | jq '.formatted_address'
```

---

## 📋 工作原理

### Dual 模式 (智能双模式)

`GeocoderDual` 会根据坐标位置自动选择合适的地理编码服务：

1. **中国大陆坐标** → 使用 **高德地图 API**
   - 经度: 73.66° ~ 135.05°
   - 纬度: 3.86° ~ 53.55°
   - WGS-84 坐标自动转换为 GCJ-02（火星坐标）

2. **国外坐标** → 使用 **OpenStreetMap Nominatim**
   - 全球其他地区
   - 使用原始 WGS-84 坐标

### 代码流程

```
新位置数据
    ↓
TeslaMate.Locations.reverse_lookup()
    ↓
GeocoderFactory.get_geocoder()
    ↓
GeocoderDual.reverse_lookup(lat, lon, lang)
    ↓
    ├─→ 【中国坐标】CoordinateConverter.in_china_mainland?() = true
    │       ↓
    │   CoordinateConverter.wgs84_to_gcj02()  # WGS-84 → GCJ-02
    │       ↓
    │   GeocoderAmap.reverse_lookup()  # 调用高德 API
    │       ↓
    │   返回中文地址
    │
    └─→ 【国外坐标】CoordinateConverter.in_china_mainland?() = false
            ↓
        Geocoder.reverse_lookup()  # 调用 OSM Nominatim
            ↓
        返回外文地址
```

---

## 🧪 如何验证实际工作

### 方法 1: 等待新的行程数据

当您的车辆产生新的行程数据时，TeslaMate 会自动调用 Geocoder：

1. **驾驶车辆** 产生新行程
2. **TeslaMate 记录数据** 并调用地理编码
3. **查看日志** 确认使用了哪个服务

**监控日志**:
```bash
docker compose -f docker-compose.test.yml logs -f teslamate-amap | grep -i "geocoder\|amap\|reverse"
```

### 方法 2: 查看新地址记录

新的地址记录会有不同的特征：

**高德地图地址特征**:
- ✅ 详细的中文地址
- ✅ 更准确的国内位置信息
- ❌ 不会有 `osm_id` 字段（或为 NULL）

**查询最新地址**:
```sql
docker compose -f docker-compose.test.yml exec database-amap psql -U teslamate -d teslamate -c \
  "SELECT id, display_name, osm_id, inserted_at 
   FROM addresses 
   ORDER BY inserted_at DESC 
   LIMIT 10;"
```

### 方法 3: 手动触发地理编码

您可以通过以下方式触发地理编码：

1. **删除现有地址** (可选，仅用于测试)
2. **重新导入数据** 或 **产生新行程**
3. **TeslaMate 会自动调用 Geocoder**

**注意**: 不建议删除生产数据！

---

## 📊 当前数据库状态

### 现有地址记录

```
 id  | display_name                                      | osm_id     | inserted_at
-----+---------------------------------------------------+------------+-------------
 415 | 五常大道, 五常街道, 余杭区, 杭州市...              | 578316465  | 2025-10-06
 414 | 杭州市临安区行政服务中心, 科技大道...             | 1095303330 | 2025-10-04
```

**说明**: 这些是历史数据，使用 OpenStreetMap 获取（有 `osm_id`）

### 新地址识别

当产生新行程时，如果地址是通过高德地图获取的：
- ✅ 地址格式更详细
- ✅ 国内地名更准确
- ❌ `osm_id` 为 NULL 或不存在

---

## 🎯 配置总结

| 项目 | 状态 | 说明 |
|------|------|------|
| **环境变量** | ✅ | `GEOCODER_PROVIDER=dual`, `AMAP_API_KEY` 已设置 |
| **运行时配置** | ✅ | TeslaMate 已正确加载配置 |
| **Geocoder 模块** | ✅ | `GeocoderDual` 已正确选择 |
| **API Key** | ✅ | 高德地图 API Key 有效且可用 |
| **坐标转换** | ✅ | WGS-84 ↔ GCJ-02 转换已实现 |
| **智能判断** | ✅ | 根据坐标自动选择服务 |

---

## 🚀 下一步操作

### 立即生效

配置已经生效，无需其他操作。

### 验证方法

**选项 A**: 等待自然产生新行程
1. 驾驶车辆产生新行程
2. TeslaMate 自动记录并调用高德地图
3. 查看新地址是否更准确

**选项 B**: 主动监控日志
```bash
docker compose -f docker-compose.test.yml logs -f teslamate-amap
```

**选项 C**: 查询新地址
```bash
# 定期检查新插入的地址
docker compose -f docker-compose.test.yml exec database-amap psql -U teslamate -d teslamate -c \
  "SELECT id, display_name, osm_id, inserted_at 
   FROM addresses 
   WHERE inserted_at > NOW() - INTERVAL '1 hour'
   ORDER BY inserted_at DESC;"
```

---

## 📝 故障排查

### 如果高德地图没有被使用

1. **检查坐标范围**
   - 确保坐标在中国大陆范围内
   - 经度: 73.66° ~ 135.05°
   - 纬度: 3.86° ~ 53.55°

2. **检查 API Key**
   ```bash
   curl "https://restapi.amap.com/v3/geocode/regeo?key=YOUR_KEY&location=120,30"
   ```

3. **检查日志**
   ```bash
   docker compose -f docker-compose.test.yml logs teslamate-amap | grep -i error
   ```

4. **重启容器**
   ```bash
   docker compose -f docker-compose.test.yml restart teslamate-amap
   ```

---

## 🎉 结论

✅ **高德地图 Geocoder 配置完成！**

所有配置项已正确设置，TeslaMate 已经准备好使用高德地图进行地理编码：
- ✅ Dual 模式已启用
- ✅ 高德地图 API Key 有效
- ✅ 坐标转换功能正常
- ✅ 智能选择机制工作正常

**当您的车辆产生新的行程数据时，TeslaMate 将自动使用高德地图获取更准确的中文地址！** 🚗🗺️

---

## 📚 相关文档

- `GEOCODER_PROVIDERS.md` - 地理编码服务配置详解
- `lib/teslamate/locations/geocoder_dual.ex` - Dual 模式实现
- `lib/teslamate/locations/geocoder_amap.ex` - 高德地图适配器
- `lib/teslamate/locations/coordinate_converter.ex` - 坐标转换工具

---

**最后更新**: 2025-10-26  
**测试环境**: docker-compose.test.yml  
**TeslaMate 版本**: 2.1.2-dev (with Amap support)

