defmodule TeslaMate.Locations.GeocoderFactory do
  @moduledoc """
  地理编码器工厂
  
  根据配置动态选择地理编码服务提供商。
  
  ## 支持的Provider
  
  - `osm` - OpenStreetMap Nominatim (默认)
    - 优点：免费、全球覆盖、无需API Key
    - 缺点：国内精度较低、可能较慢
  
  - `amap` - 高德地图
    - 优点：国内精度高、响应快、POI丰富
    - 缺点：需要API Key、主要覆盖中国
  
  - `dual` - 智能双模式
    - 优点：自动选择最佳服务、全球最优精度
    - 缺点：需要API Key
  
  ## 配置方式
  
  通过环境变量配置：
  
      GEOCODER_PROVIDER=osm    # 默认，使用OpenStreetMap
      GEOCODER_PROVIDER=amap   # 使用高德地图
      GEOCODER_PROVIDER=dual   # 智能双模式
      
      # 使用高德时必须设置
      AMAP_API_KEY=your-api-key
  
  ## 错误处理
  
  - 如果配置了amap或dual但未提供API Key，将抛出异常
  - 如果provider值无效，将警告并降级到osm
  """

  require Logger

  alias TeslaMate.Locations.{Geocoder, GeocoderAmap, GeocoderDual}

  @doc """
  获取当前配置的地理编码器模块
  
  ## 返回值
  
  返回Geocoder模块，可以是：
  - `TeslaMate.Locations.Geocoder` (OpenStreetMap)
  - `TeslaMate.Locations.GeocoderAmap` (高德地图)
  - `TeslaMate.Locations.GeocoderDual` (智能双模式)
  
  ## 示例
  
      iex> geocoder = GeocoderFactory.get_geocoder()
      TeslaMate.Locations.Geocoder
      
      iex> geocoder.reverse_lookup(39.9, 116.4, "zh-CN")
      {:ok, %{display_name: "北京市...", ...}}
  """
  def get_geocoder do
    config = Application.get_env(:teslamate, :geocoder, [])
    provider = Keyword.get(config, :provider, "osm")

    case String.downcase(to_string(provider)) do
      "amap" ->
        validate_amap_config!(config)
        Logger.info("Geocoder: Using Amap (高德地图)")
        GeocoderAmap

      "dual" ->
        validate_amap_config!(config)
        Logger.info("Geocoder: Using Dual mode (智能双模式: 国内高德/国外OSM)")
        GeocoderDual

      "osm" ->
        Logger.info("Geocoder: Using OpenStreetMap Nominatim")
        Geocoder

      other ->
        Logger.warning(
          "Unknown geocoder provider: #{inspect(other)}, falling back to OpenStreetMap"
        )

        Geocoder
    end
  end

  @doc """
  验证当前配置是否有效
  
  ## 返回值
  
  - `:ok` - 配置有效
  - `{:error, reason}` - 配置无效
  """
  def validate_config do
    config = Application.get_env(:teslamate, :geocoder, [])
    provider = Keyword.get(config, :provider, "osm")

    case String.downcase(to_string(provider)) do
      provider when provider in ["amap", "dual"] ->
        case Keyword.get(config, :amap_key) do
          nil -> {:error, :missing_amap_key}
          "" -> {:error, :empty_amap_key}
          _key -> :ok
        end

      "osm" ->
        :ok

      other ->
        {:error, {:unknown_provider, other}}
    end
  end

  @doc """
  获取当前provider的描述信息
  """
  def provider_info do
    config = Application.get_env(:teslamate, :geocoder, [])
    provider = Keyword.get(config, :provider, "osm")
    has_key = Keyword.get(config, :amap_key) != nil

    case String.downcase(to_string(provider)) do
      "osm" ->
        %{
          provider: :osm,
          name: "OpenStreetMap Nominatim",
          description: "免费全球地理编码服务",
          requires_key: false,
          coverage: :global
        }

      "amap" ->
        %{
          provider: :amap,
          name: "高德地图",
          description: "高精度中国地理编码服务",
          requires_key: true,
          key_configured: has_key,
          coverage: :china
        }

      "dual" ->
        %{
          provider: :dual,
          name: "智能双模式",
          description: "国内使用高德，国外使用OSM",
          requires_key: true,
          key_configured: has_key,
          coverage: :global
        }

      other ->
        %{
          provider: :unknown,
          name: to_string(other),
          description: "未知provider，将使用OSM",
          requires_key: false,
          coverage: :unknown
        }
    end
  end

  # 验证高德配置
  defp validate_amap_config!(config) do
    case Keyword.get(config, :amap_key) do
      nil ->
        raise_config_error(:missing_key)

      "" ->
        raise_config_error(:empty_key)

      key ->
        # 验证key格式（高德API key是32位字母数字）
        if String.length(key) < 10 do
          Logger.warning("AMAP_API_KEY seems too short, please verify it's correct")
        end

        :ok
    end
  end

  defp raise_config_error(:missing_key) do
    raise """
    
    ╔═══════════════════════════════════════════════════════════════╗
    ║  Configuration Error: AMAP_API_KEY is required                ║
    ╚═══════════════════════════════════════════════════════════════╝
    
    You have configured GEOCODER_PROVIDER to use Amap (高德地图),
    but AMAP_API_KEY environment variable is not set.
    
    To fix this issue, choose one of the following options:
    
    Option 1: Set the API key (recommended for users in China)
    ──────────────────────────────────────────────────────────────
      export AMAP_API_KEY=your-api-key-here
      
      Or in docker-compose.yml:
        environment:
          AMAP_API_KEY: your-api-key-here
    
    Option 2: Switch back to OpenStreetMap (no API key needed)
    ──────────────────────────────────────────────────────────────
      export GEOCODER_PROVIDER=osm
      
      Or remove GEOCODER_PROVIDER from your configuration.
    
    How to get Amap API key:
    ──────────────────────────────────────────────────────────────
      1. Visit: https://lbs.amap.com/
      2. Register/Login
      3. Create application
      4. Add Key (select "Web服务" platform)
      5. Copy the API key
    
    For more information, visit:
      https://lbs.amap.com/api/webservice/guide/api/georegeo
    
    """
  end

  defp raise_config_error(:empty_key) do
    raise """
    AMAP_API_KEY is set but empty. 
    Please provide a valid API key or switch to GEOCODER_PROVIDER=osm
    """
  end
end

