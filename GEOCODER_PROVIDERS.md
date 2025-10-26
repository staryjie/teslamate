# Geocoder Provider Configuration

TeslaMate supports multiple geocoding service providers for address lookup. You can choose the best provider for your location and needs.

## Supported Providers

### 1. OpenStreetMap (OSM) - Default

**Best for:** Global users, no API key required

- ✅ Free and open source
- ✅ Global coverage
- ✅ No registration needed
- ⚠️ Lower accuracy in China
- ⚠️ Rate limited (1 request/second recommended)

**Configuration:**
```bash
# Default - no configuration needed
# Or explicitly set:
GEOCODER_PROVIDER=osm
```

### 2. Amap (高德地图)

**Best for:** Users primarily in China

- ✅ High accuracy in China (down to building level)
- ✅ Rich POI data (charging stations, parking lots)
- ✅ Fast response time in China
- ✅ 300,000 requests/day free quota
- ⚠️ Requires API key
- ⚠️ Limited coverage outside China

**Configuration:**
```bash
GEOCODER_PROVIDER=amap
AMAP_API_KEY=your-api-key-here
```

### 3. Dual Mode (Smart) - Recommended

**Best for:** Users who travel both in and outside China

- ✅ Best of both worlds
- ✅ Automatic provider selection
- ✅ China: Uses Amap (high accuracy)
- ✅ Abroad: Uses OpenStreetMap (global coverage)
- ✅ Seamless cross-border travel
- ⚠️ Requires Amap API key

**Configuration:**
```bash
GEOCODER_PROVIDER=dual
AMAP_API_KEY=your-api-key-here
```

## Getting Started

### Step 1: Choose Your Provider

Based on your location and needs:

| Your Location | Recommended Provider | Setup Effort |
|--------------|---------------------|--------------|
| China mainland only | `amap` | Medium |
| Outside China only | `osm` (default) | None |
| Travel between China and abroad | `dual` | Medium |
| No preference / Don't want to register | `osm` (default) | None |

### Step 2: Get Amap API Key (if needed)

Only required for `amap` or `dual` providers.

1. Visit [Amap Open Platform](https://lbs.amap.com/)
2. Register/Login (can use Alipay/Taobao account)
3. Go to Console → Applications → My Applications
4. Create New Application
5. Add Key:
   - Platform: **Web服务** (Web Service) ⚠️ Important!
   - Name: TeslaMate
6. Copy the API Key

**Free Quota:** 300,000 requests/day (sufficient for personal use)

### Step 3: Configure Docker

#### Using docker-compose.yml

```yaml
services:
  teslamate:
    image: teslamate/teslamate:latest
    environment:
      # Option 1: Use OSM (default, no setup needed)
      # No configuration required
      
      # Option 2: Use Amap only
      # GEOCODER_PROVIDER: "amap"
      # AMAP_API_KEY: "your-api-key-here"
      
      # Option 3: Use Dual mode (recommended for China users)
      GEOCODER_PROVIDER: "dual"
      AMAP_API_KEY: "your-api-key-here"
      
      # Other existing settings...
      DATABASE_USER: teslamate
      DATABASE_PASS: secret
      # ...
```

#### Using .env file (recommended for security)

```bash
# .env
GEOCODER_PROVIDER=dual
AMAP_API_KEY=a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6
```

```yaml
# docker-compose.yml
services:
  teslamate:
    env_file: .env
    # ...
```

**Important:** Add `.env` to `.gitignore` to avoid committing your API key!

### Step 4: Restart TeslaMate

```bash
docker-compose down
docker-compose up -d
```

Check logs to verify:
```bash
docker-compose logs -f teslamate
```

You should see:
```
[info] Geocoder: Using Dual mode (智能双模式: 国内高德/国外OSM)
```

## How Dual Mode Works

Dual mode intelligently selects the best provider based on GPS coordinates:

```
┌─────────────────────────────────────────┐
│  Vehicle reports GPS coordinates        │
└───────────────┬─────────────────────────┘
                │
                ▼
      Is coordinate in China?
                │
        ┌───────┴───────┐
        │               │
       Yes             No
        │               │
        ▼               ▼
   Use Amap        Use OpenStreetMap
  (高德地图)         (全球覆盖)
        │               │
        └───────┬───────┘
                │
                ▼
    Store address in database
```

**Coordinate Detection:**
- China mainland: lat 18-54°N, lon 73-135°E
- Excludes: Hong Kong, Macau, Taiwan (better with OSM)

## Coordinate Systems

### Important Note for China Users

GPS coordinates use different systems:
- **WGS84**: Standard GPS coordinates (used by Tesla)
- **GCJ02**: Chinese encrypted coordinates (used by Amap)

TeslaMate automatically handles conversion between these systems. No action needed!

### Technical Details

```elixir
# WGS84 (GPS) → GCJ02 (Amap)
Tesla coords → Convert → Query Amap → Store in DB
39.908823°N   39.910xxx°N
116.397470°E  116.403xxx°E
              (~50-500m offset)
```

## Troubleshooting

### Error: "AMAP_API_KEY is required"

**Cause:** Set `GEOCODER_PROVIDER=amap` or `dual` but didn't provide API key

**Solutions:**
1. Set `AMAP_API_KEY` environment variable, or
2. Change back to `GEOCODER_PROVIDER=osm`

### Error: "API error: INVALID_USER_KEY"

**Cause:** Invalid or incorrect API key

**Solutions:**
1. Verify API key is correct
2. Ensure you created **Web服务** (Web Service) key, not JS API
3. Check key hasn't been disabled in Amap console

### Addresses still inaccurate in China

**Cause:** Using OSM provider

**Solutions:**
1. Switch to `amap` or `dual` provider
2. Refresh existing addresses (new feature needed)

### Dual mode not working

**Check logs:**
```bash
docker-compose logs teslamate | grep -i geocoder
```

Should show:
```
[debug] Using Amap for coordinates in China: 39.9, 116.4
[debug] Using OpenStreetMap for coordinates outside China: 35.7, 139.7
```

## Performance Comparison

### Accuracy Test: Beijing Location

| Provider | Address Returned | Accuracy |
|---------|------------------|----------|
| OSM | "北京市朝阳区某街道" | Street level ⭐⭐⭐ |
| Amap | "北京市朝阳区朝阳路123号世纪大厦" | Building level ⭐⭐⭐⭐⭐ |

### Response Time (from China)

| Provider | Average Response | Rating |
|---------|-----------------|--------|
| OSM | 800-1500ms | ⭐⭐⭐ |
| Amap | 200-500ms | ⭐⭐⭐⭐⭐ |

## Advanced Configuration

### Custom Amap Endpoint

For using Amap private cloud or proxy:

```bash
AMAP_ENDPOINT=https://your-custom-endpoint.com/v3
```

### Logging Level

Enable detailed geocoding logs:

```elixir
# config/runtime.exs
config :logger, level: :debug
```

## Migration from OSM to Amap

### For New Installations

Simply configure before first use. All addresses will use the new provider.

### For Existing Installations

Existing addresses remain unchanged. Only new locations will use the new provider.

**To refresh existing addresses** (coming soon):
```bash
docker-compose exec teslamate bin/teslamate rpc "TeslaMate.Locations.refresh_all_addresses()"
```

## Grafana Map Tiles Configuration

In addition to address geocoding, you can also configure which map tiles are used in Grafana dashboards for visualization.

### Why Configure Map Tiles?

- **Consistency**: Use the same provider for both geocoding and map display
- **Performance**: Amap tiles load faster in China
- **Appearance**: Different tile styles for different preferences

### Configuration

Map tiles are configured separately from geocoding service:

```yaml
# docker-compose.yml
services:
  grafana:
    environment:
      # Map tiles configuration
      GRAFANA_MAP_TILE_PROVIDER: amap  # osm | amap | custom
      AMAP_API_KEY: your-api-key       # Required for amap
```

### Supported Tile Providers

#### 1. OpenStreetMap (Default)

```bash
GRAFANA_MAP_TILE_PROVIDER=osm
# No additional configuration needed
```

- Free and open source
- Good global coverage
- Standard cartography style

#### 2. Amap (高德地图)

```bash
GRAFANA_MAP_TILE_PROVIDER=amap
# No API key needed for tiles! (uses public tile service)
```

- Detailed maps for China
- Chinese labels and POIs
- Faster loading in China
- **Free**: Uses Amap's public tile service (no authentication required)
- **Note**: This is different from geocoding - tiles don't need API key!

#### 3. Custom Tile Server

```bash
GRAFANA_MAP_TILE_PROVIDER=custom
GRAFANA_MAP_TILE_URL=https://your-tile-server.com/{z}/{x}/{y}.png
```

Useful for:
- Self-hosted tile servers
- Alternative providers (Mapbox, Stamen, etc.)
- Custom styled maps

### Example: Full Configuration

```yaml
version: "3"

services:
  teslamate:
    environment:
      # Address geocoding: Requires API key
      GEOCODER_PROVIDER: dual
      AMAP_API_KEY: your-api-key
  
  grafana:
    environment:
      # Map tiles: No API key needed!
      GRAFANA_MAP_TILE_PROVIDER: amap
      # AMAP_API_KEY not required for tiles
```

### Affected Dashboards

Map tiles are used in these dashboards:
- **Visited** - Lifetime driving map
- **Locations** - Location-based visualizations  
- **Drive Details** - Individual drive routes
- **Trip** - Trip visualization

### Technical Details

The tile configuration is applied when Grafana container starts:

1. Entrypoint script runs
2. Scans all dashboard JSON files
3. Updates `basemap` configuration
4. Grafana starts with configured tiles

Changes require Grafana container restart:

```bash
docker-compose restart grafana
```

### Tile URL Formats

Different providers use different URL patterns:

**OpenStreetMap:**
```
https://tile.openstreetmap.org/{z}/{x}/{y}.png
```

**Amap:**
```
https://webrd0{1-4}.is.autonavi.com/appmaptile?lang=zh_cn&size=1&scale=1&style=8&x={x}&y={y}&z={z}
```
Note: `{1-4}` means load-balanced across 4 servers (webrd01-04)

**Custom (example - Mapbox):**
```
https://api.mapbox.com/styles/v1/mapbox/streets-v11/tiles/{z}/{x}/{y}?access_token=YOUR_TOKEN
```

### Troubleshooting

**Tiles not loading:**
1. Check Grafana logs: `docker-compose logs grafana`
2. Verify API key is correct
3. Check network connectivity
4. Try switching back to OSM to isolate issue

**Tiles still showing old provider:**
1. Restart Grafana container: `docker-compose restart grafana`
2. Clear browser cache
3. Check dashboard JSON wasn't manually modified

**Mixed tiles (some dashboards different):**
- Some dashboards might have been manually customized
- Backup and restore dashboards to apply consistent configuration

## FAQ

### Q: Can I use both providers simultaneously?

**A:** Yes! Use `GEOCODER_PROVIDER=dual` mode.

### Q: Does it cost money?

**A:** Amap is free for personal use (300k requests/day). OpenStreetMap is always free. Amap tiles may have different pricing.

### Q: Will my existing data be affected?

**A:** No, existing addresses remain unchanged. Only new lookups use the new provider.

### Q: Can I switch providers later?

**A:** Yes, just change the environment variable and restart.

### Q: What about privacy?

**A:** 
- OSM: Your queries go to nominatim.openstreetmap.org
- Amap: Your queries go to restapi.amap.com (Chinese servers)
- Both receive GPS coordinates during lookup
- Consider hosting your own Nominatim instance for maximum privacy

### Q: Do I need to match geocoding and tile providers?

**A:** No, they're independent. You can use:
- Geocoding: dual, Tiles: osm (most privacy-friendly)
- Geocoding: dual, Tiles: amap (best for China)
- Any combination that works for you

### Q: Why does geocoding need API key but tiles don't?

**A:** These are two different services:
- **Geocoding** (坐标→地址): Uses Amap Web Service API, requires authentication
- **Map Tiles** (地图图片): Uses Amap's public tile servers, freely accessible

Think of it like:
- Geocoding = asking "what's the address?" → needs API key
- Tiles = downloading public map images → no key needed

### Q: Can I use tiles without any API key at all?

**A:** Yes! For Grafana map tiles, you can use:
```yaml
GRAFANA_MAP_TILE_PROVIDER: amap
# That's it! No AMAP_API_KEY needed
```

Only set `AMAP_API_KEY` if you're also using geocoding (`GEOCODER_PROVIDER=amap` or `dual`).

## Support

For issues or questions:
1. Check [TeslaMate Documentation](https://docs.teslamate.org)
2. Visit [TeslaMate Forum](https://github.com/teslamate-org/teslamate/discussions)
3. Open [GitHub Issue](https://github.com/teslamate-org/teslamate/issues)

## Credits

- Coordinate conversion algorithm: [eviltransform](https://github.com/googollee/eviltransform)
- Amap API: [高德开放平台](https://lbs.amap.com/)
- OpenStreetMap: [Nominatim](https://nominatim.openstreetmap.org/)
- Grafana Geomap Panel: [Grafana Labs](https://grafana.com/)

