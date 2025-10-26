defmodule TeslaMate.Locations.GeocoderDual do
  @moduledoc """
  智能双模式地理编码器
  
  根据坐标位置自动选择最合适的地理编码服务：
  - 中国大陆境内：使用高德地图（更准确）
  - 其他地区：使用OpenStreetMap（全球覆盖）
  
  ## 优势
  
  - 自动切换：无需手动配置，根据GPS位置智能选择
  - 最佳精度：国内外都能获得最准确的地址信息
  - 跨国行驶：适合经常跨境的用户
  - 容错处理：一个服务失败时自动尝试另一个
  
  ## 使用场景
  
  适用于以下用户：
  - 主要在中国使用，偶尔出国
  - 经常跨境行驶（如香港-深圳）
  - 需要全球最佳地址精度
  
  ## 配置
  
  需要设置环境变量：
    - GEOCODER_PROVIDER=dual
    - AMAP_API_KEY=your-api-key
  """

  require Logger

  alias TeslaMate.Locations.{Geocoder, GeocoderAmap, CoordinateConverter}

  @doc """
  智能逆地理编码
  
  自动判断坐标位置，选择最合适的服务。
  
  ## 参数
  
    - lat: 纬度 (WGS84)
    - lon: 经度 (WGS84)
    - lang: 语言代码
  
  ## 返回值
  
    - `{:ok, address}` - 成功返回地址信息
    - `{:error, reason}` - 失败返回错误原因
  """
  def reverse_lookup(lat, lon, lang \\ "en") do
    if in_china_mainland?(lat, lon) do
      # 中国大陆：优先使用高德
      Logger.debug("Using Amap for coordinates in China: #{lat}, #{lon}")

      case GeocoderAmap.reverse_lookup(lat, lon, translate_lang(lang)) do
        {:ok, address} ->
          {:ok, address}

        {:error, reason} ->
          Logger.warning(
            "Amap lookup failed: #{inspect(reason)}, falling back to OpenStreetMap"
          )

          fallback_to_osm(lat, lon, lang, reason)
      end
    else
      # 国外：优先使用OpenStreetMap
      Logger.debug("Using OpenStreetMap for coordinates outside China: #{lat}, #{lon}")

      case Geocoder.reverse_lookup(lat, lon, lang) do
        {:ok, address} ->
          {:ok, address}

        {:error, reason} ->
          Logger.warning(
            "OpenStreetMap lookup failed: #{inspect(reason)}, trying Amap as fallback"
          )

          # 即使在国外，也尝试高德作为备用（某些邻近国家可能有数据）
          fallback_to_amap(lat, lon, lang, reason)
      end
    end
  end

  @doc """
  批量查询地址详情
  
  根据每个地址的位置分别选择最合适的服务。
  """
  def details(addresses, lang \\ "en") when is_list(addresses) do
    Logger.info("Dual mode: Processing #{length(addresses)} addresses")

    # 按地理位置分组
    {china_addresses, foreign_addresses} =
      Enum.split_with(addresses, fn addr ->
        in_china_mainland?(addr.latitude, addr.longitude)
      end)

    # 并行处理两个地区
    tasks = [
      Task.async(fn ->
        if china_addresses != [] do
          Logger.debug("Processing #{length(china_addresses)} China addresses with Amap")

          case GeocoderAmap.details(china_addresses, translate_lang(lang)) do
            {:ok, results} -> results
            {:error, _} -> []
          end
        else
          []
        end
      end),
      Task.async(fn ->
        if foreign_addresses != [] do
          Logger.debug("Processing #{length(foreign_addresses)} foreign addresses with OSM")

          case Geocoder.details(foreign_addresses, lang) do
            {:ok, results} -> results
            {:error, _} -> []
          end
        else
          []
        end
      end)
    ]

    results =
      tasks
      |> Task.await_many(:timer.seconds(60))
      |> List.flatten()

    {:ok, results}
  end

  # 判断坐标是否在中国大陆范围内
  defp in_china_mainland?(lat, lon) do
    CoordinateConverter.in_china?(lat, lon) and not in_special_region?(lat, lon)
  end

  # 排除特殊地区（香港、澳门、台湾）
  # 这些地区高德地图数据可能不完整，建议使用OSM
  defp in_special_region?(lat, lon) do
    # 香港
    (lat >= 22.15 and lat <= 22.58 and lon >= 113.82 and lon <= 114.43) or
      # 澳门
      (lat >= 22.1 and lat <= 22.22 and lon >= 113.52 and lon <= 113.60) or
      # 台湾
      (lat >= 21.9 and lat <= 25.3 and lon >= 119.3 and lon <= 122.0)
  end

  # 降级到OpenStreetMap
  defp fallback_to_osm(lat, lon, lang, original_error) do
    case Geocoder.reverse_lookup(lat, lon, lang) do
      {:ok, address} ->
        Logger.info("Successfully used OSM as fallback")
        {:ok, address}

      {:error, osm_error} ->
        Logger.error("Both geocoders failed. Amap: #{inspect(original_error)}, OSM: #{inspect(osm_error)}")
        {:error, {:both_failed, amap: original_error, osm: osm_error}}
    end
  end

  # 降级到高德地图
  defp fallback_to_amap(lat, lon, lang, original_error) do
    case GeocoderAmap.reverse_lookup(lat, lon, translate_lang(lang)) do
      {:ok, address} ->
        Logger.info("Successfully used Amap as fallback")
        {:ok, address}

      {:error, amap_error} ->
        Logger.error("Both geocoders failed. OSM: #{inspect(original_error)}, Amap: #{inspect(amap_error)}")
        {:error, {:both_failed, osm: original_error, amap: amap_error}}
    end
  end

  # 语言代码转换：将常见语言代码转换为高德支持的格式
  defp translate_lang("en"), do: "en"
  defp translate_lang("zh"), do: "zh-CN"
  defp translate_lang("zh-CN"), do: "zh-CN"
  defp translate_lang("zh-TW"), do: "zh-CN"
  defp translate_lang(_), do: "zh-CN"
end

