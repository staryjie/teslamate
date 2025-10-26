# Grafana Dashboard 中文翻译总结

## 📊 翻译概览

**翻译时间**: 2025-10-26  
**翻译范围**: 所有 35 个 Grafana Dashboard 文件  
**参考标准**: `battery-health.json` 的翻译风格

---

## ✅ 翻译内容

### 1. Dashboard 主标题
已翻译所有 dashboard 的主标题，例如：
- `Battery Health` → `电池健康`
- `Charges` → `充电记录`
- `Charging Stats` → `充电统计`
- `Drive Stats` → `行驶统计`
- `Overview` → `概览`
- `Efficiency` → `效率分析`
- 等等...

### 2. Panel 标题
已翻译 panel 标题，包括：
- `Battery Capacity` → `电池容量`
- `Ranges [$preferred_range]` → `续航 [$preferred_range]`
- `Drive Stats` → `行驶统计`
- `AC/DC - Energy Used` → `交流/直流 - 充电量`
- `Estimated Degradation` → `预计衰减 (%)`
- `Battery Health` → `电池健康度 (%)`
- `Charging Stats` → `充电统计`
- `Current SOC` → `当前电量 SOC`
- `Efficiency` → `综合能耗`
- `Current Stored Energy` → `当前电池电量储能`
- `Battery Capacity by Mileage` → `电池容量随里程变化`

### 3. SQL 查询中的列名
已翻译 SQL `SELECT` 语句中的列名（带双引号的字符串），例如：
- `"Usable (new)"` → `"出厂容量"`
- `"Usable (now)"` → `"当前容量"`
- `"Difference"` → `"容量损失"`
- `"Max range (new)"` → `"最大续航 (新车)"`
- `"Max range (now)"` → `"最大续航 (现在)"`
- `"Range lost"` → `"衰减续航"`
- `"Logged"` → `"已记录数据"`
- `"Mileage"` → `"已记录里程"`
- `"Odometer"` → `"车辆总里程"`
- `"Data lost (not logged)"` → `"缺失里程 (未记录)"`
- `"# of Charges"` → `"充电次数"`
- `"# of Charging cycles"` → `"循环次数"`
- `"Total Energy added"` → `"总充电量"`
- `"Total Energy used"` → `"总耗电量"`
- `"Charging Efficiency"` → `"充电效率"`

### 4. SQL CASE 语句中的字符串
已翻译 SQL 中的字符串常量，例如：
- `'DC'` → `'直流'`
- `'AC'` → `'交流'`

这样在 Grafana 图表中，图例会显示为"直流"和"交流"而不是"DC"和"AC"。

### 5. fieldConfig.overrides 中的 displayName
已翻译 field 配置中的显示名称，例如：
- `"Max range (new)"` → `"最大续航 (新车)"`
- `"Max range (now)"` → `"最大续航 (现在)"`
- `"Range lost"` → `"衰减续航"`

### 6. 变量标签
已翻译 dashboard 变量的标签，例如：
- `Car` → `车架号`
- `Length Unit` → `长度单位`
- `Temperature Unit` → `温度单位`
- `Custom Battery Capacity (kWh) when new` → `自定义新车电池容量 (kWh)`
- `Custom Max Range when new` → `自定义新车最大续航 (km)`

---

## 📁 已翻译的文件列表

### 主目录 (`grafana/dashboards/`)
1. battery-health.json - **电池健康**
2. charge-level.json - **电量水平**
3. charges.json - **充电记录**
4. charging-stats.json - **充电统计**
5. ChargingCostsStats.json - **充电成本统计**
6. ChargingCurveStats.json - **充电曲线统计**
7. ContinuousTrips.json - **连续行程**
8. CurrentChargeView.json - **当前充电视图**
9. CurrentDriveView.json - **当前行驶视图**
10. CurrentState.json - **当前状态**
11. database-info.json - **数据库信息**
12. DCChargingCurvesByCarrier.json - **各运营商直流充电曲线**
13. drives.json - **行程记录**
14. drive-stats.json - **行驶统计**
15. efficiency.json - **效率分析**
16. IncompleteData.json - **不完整数据**
17. locations.json - **位置信息**
18. mileage.json - **里程统计**
19. MileageStats.json - **里程统计详情**
20. overview.json - **概览**
21. projected-range.json - **预计续航**
22. SpeedRates.json - **速度分布**
23. states.json - **状态**
24. statistics.json - **统计**
25. timeline.json - **时间线**
26. tire-pressure.json - **胎压监测**
27. TrackingDrives.json - **行程追踪**
28. trip.json - **单次行程**
29. updates.json - **更新记录**
30. vampire-drain.json - **静置损耗**
31. visited.json - **访问位置**

### Internal 目录 (`grafana/dashboards/internal/`)
32. charge-details.json - **充电详情**
33. drive-details.json - **行程详情**
34. home.json - **主页**

### Reports 目录 (`grafana/dashboards/reports/`)
35. dutch-tax.json - **荷兰税务**

---

## 🔧 翻译工具

### 使用的脚本
**`scripts/translate-dashboards-comprehensive.py`**

这个 Python 脚本能够：
- ✅ 翻译 dashboard 主标题
- ✅ 翻译 panel 标题
- ✅ 翻译 SQL 查询中的列名（双引号字符串）
- ✅ 翻译 SQL CASE 语句中的字符串常量
- ✅ 翻译 fieldConfig.overrides 中的 displayName
- ✅ 翻译变量标签
- ✅ 自动备份原始文件
- ✅ 保持 JSON 格式不变

### 运行命令
```bash
cd /data/Code/teslamate
python3 scripts/translate-dashboards-comprehensive.py
```

---

## 📦 备份信息

**备份目录**: `grafana/dashboards_backup_20251026_123853`

### 恢复原始英文版本
如需恢复到翻译前的英文版本：
```bash
cd /data/Code/teslamate
rm -rf grafana/dashboards
mv grafana/dashboards_backup_20251026_123853 grafana/dashboards
```

然后重新构建 Grafana 镜像并重启容器。

---

## 🎯 翻译原则

1. **完全匹配翻译**: 只翻译明确定义的术语，避免破坏代码或变量名
2. **保持一致性**: 相同的英文术语在所有 dashboard 中使用相同的中文翻译
3. **参考标准**: 以 `battery-health.json` 的翻译风格为参考
4. **技术准确性**: 使用准确的专业术语（如"交流/直流"而非"慢充/快充"）
5. **用户友好**: 使用通俗易懂的中文表达

---

## 🚀 部署步骤

### 1. 重新构建 Grafana 镜像
```bash
cd /data/Code/teslamate
docker build -t grafana-amap:test -f grafana/Dockerfile grafana/
```

### 2. 重启 Grafana 容器
```bash
docker compose -f docker-compose.test.yml rm -s -f grafana-amap
docker compose -f docker-compose.test.yml up -d grafana-amap
```

### 3. 访问 Grafana
打开浏览器访问：`http://YOUR_IP:6500`

现在所有 dashboard 都应该显示中文界面了！

---

## 💡 注意事项

1. **SQL 查询的列名**: 翻译的是 `SELECT` 语句中带双引号的列名，不影响数据库表结构
2. **变量名不变**: Dashboard 中的变量名（如 `$car_id`, `$length_unit`）保持不变
3. **格式化字段**: 某些格式化字段（如 `$preferred_range`）保持不变
4. **数据兼容性**: 翻译不影响数据查询和显示，只改变用户界面的显示文本
5. **持续更新**: 如果上游 TeslaMate 添加新的 dashboard，需要手动翻译或重新运行翻译脚本

---

## 📝 术语对照表

### 电池相关
| 英文 | 中文 |
|------|------|
| Battery Capacity | 电池容量 |
| Battery Health | 电池健康度 |
| Battery Level | 电池电量 |
| Usable (new) | 出厂容量 |
| Usable (now) | 当前容量 |
| Difference | 容量损失 |
| Degradation | 衰减 |
| SOC | 电量 |

### 续航相关
| 英文 | 中文 |
|------|------|
| Range | 续航里程 |
| Max range (new) | 最大续航 (新车) |
| Max range (now) | 最大续航 (现在) |
| Range lost | 衰减续航 |
| Ideal Range | 理想续航 |
| Rated Range | 额定续航 |
| Projected Range | 预计续航 |

### 充电相关
| 英文 | 中文 |
|------|------|
| AC | 交流 |
| DC | 直流 |
| Charge | 充电 |
| Charges | 充电记录 |
| Charging Stats | 充电统计 |
| Energy Used | 充电量 |
| Energy Added | 充入电量 |
| # of Charges | 充电次数 |
| # of Charging cycles | 循环次数 |
| Charging Efficiency | 充电效率 |

### 行驶相关
| 英文 | 中文 |
|------|------|
| Drive | 行驶 |
| Drives | 行程记录 |
| Drive Stats | 行驶统计 |
| Mileage | 已记录里程 |
| Odometer | 车辆总里程 |
| Logged | 已记录数据 |
| Data lost | 缺失里程 |
| Trip | 单次行程 |

### 其他
| 英文 | 中文 |
|------|------|
| Efficiency | 综合能耗/效率 |
| Overview | 概览 |
| Statistics | 统计 |
| Timeline | 时间线 |
| Location | 位置 |
| Temperature | 温度 |
| Speed | 速度 |
| Power | 功率 |

---

## ✨ 成果展示

- ✅ 35 个 dashboard 文件全部翻译完成
- ✅ Dashboard 主标题全部中文化
- ✅ Panel 标题全部中文化
- ✅ SQL 查询列名中文化
- ✅ 图例和字段名中文化
- ✅ 变量标签中文化
- ✅ 保持代码功能完全不变
- ✅ 用户界面完全中文化

现在您的 TeslaMate Grafana 界面已经完全中文化，更加符合中国用户的使用习惯！🎉

