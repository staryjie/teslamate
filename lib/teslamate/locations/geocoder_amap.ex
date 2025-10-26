defmodule TeslaMate.Locations.GeocoderAmap do
  @moduledoc """
  高德地图地理编码适配器
  
  使用高德地图Web服务API进行逆地理编码查询。
  适用于中国大陆地区，提供更准确的地址信息。
  
  ## 配置
  
  需要设置环境变量：
    - AMAP_API_KEY: 高德地图Web服务API Key
    - AMAP_ENDPOINT: (可选) 自定义API端点
  
  ## 坐标系统
  
  - 输入: WGS84坐标系 (GPS标准坐标)
  - 高德API: GCJ02坐标系 (火星坐标)
  - 自动进行坐标转换
  """

  use Tesla, only: [:get]
  require Logger

  @version Mix.Project.config()[:version]

  adapter Tesla.Adapter.Finch, name: TeslaMate.HTTP, receive_timeout: 30_000

  plug Tesla.Middleware.BaseUrl, base_url()
  plug Tesla.Middleware.Headers, [{"user-agent", "TeslaMate/#{@version}"}]
  plug Tesla.Middleware.JSON
  plug Tesla.Middleware.Logger, debug: true, log_level: &log_level/1

  alias TeslaMate.Locations.{Address, CoordinateConverter}

  @doc """
  逆地理编码：将经纬度坐标转换为地址信息
  
  ## 参数
  
    - lat: 纬度 (WGS84)
    - lon: 经度 (WGS84)
    - lang: 语言代码 (默认 "zh-CN")
  
  ## 返回值
  
    - `{:ok, address}` - 成功返回地址信息
    - `{:error, reason}` - 失败返回错误原因
  """
  def reverse_lookup(lat, lon, lang \\ "zh-CN") do
    # 将WGS84坐标转换为GCJ02 (高德使用的坐标系)
    {gcj_lat, gcj_lon} = CoordinateConverter.wgs84_to_gcj02(lat, lon)

    params = [
      key: api_key(),
      # 注意：高德API要求经度在前
      location: "#{gcj_lon},#{gcj_lat}",
      extensions: "all",
      output: "JSON"
    ]

    with {:ok, response} <- query("/geocode/regeo", params),
         {:ok, address} <- into_address(response, lat, lon) do
      {:ok, address}
    end
  end

  @doc """
  批量查询地址详情
  
  注意：高德地图不直接支持类似OSM的批量查询，需要逐个查询。
  为了避免频繁调用，实现了简单的批处理。
  """
  def details(addresses, lang \\ "zh-CN") when is_list(addresses) do
    Logger.info("Amap: Batch querying #{length(addresses)} addresses")

    results =
      addresses
      |> Enum.with_index()
      |> Enum.map(fn {%Address{latitude: lat, longitude: lon} = addr, index} ->
        # 每个请求间隔，避免超过QPS限制
        if index > 0, do: Process.sleep(100)

        case reverse_lookup(lat, lon, lang) do
          {:ok, new_addr} -> new_addr
          {:error, reason} ->
            Logger.warning("Failed to query address for #{lat},#{lon}: #{inspect(reason)}")
            nil
        end
      end)
      |> Enum.reject(&is_nil/1)

    {:ok, results}
  end

  defp query(path, params) do
    case get(path, query: params) do
      {:ok, %Tesla.Env{status: 200, body: %{"status" => "1", "regeocode" => regeocode}}} ->
        {:ok, regeocode}

      {:ok, %Tesla.Env{status: 200, body: %{"status" => "0", "info" => info}}} ->
        {:error, "Amap API error: #{info}"}

      {:ok, %Tesla.Env{body: %{"infocode" => code, "info" => info}}} ->
        {:error, "Amap API error (#{code}): #{info}"}

      {:ok, %Tesla.Env{} = env} ->
        {:error, {:unexpected_response, env}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  # 将高德地图的响应转换为TeslaMate的Address格式
  defp into_address(regeocode, original_lat, original_lon) do
    address_component = regeocode["addressComponent"]
    formatted_address = regeocode["formatted_address"]

    # 生成伪OSM ID (使用经纬度哈希)
    pseudo_osm_id = generate_pseudo_osm_id(original_lat, original_lon)

    # 尝试获取POI名称
    poi_name =
      case regeocode["pois"] do
        [poi | _] -> poi["name"]
        _ -> nil
      end

    address = %{
      display_name: formatted_address || "Unknown",
      # 使用 "amap" 标识来源，配合伪ID形成唯一标识
      osm_type: "amap",
      osm_id: pseudo_osm_id,
      latitude: original_lat,
      longitude: original_lon,
      name: poi_name,
      house_number: get_in(address_component, ["streetNumber", "number"]),
      road: get_in(address_component, ["streetNumber", "street"]),
      neighbourhood: get_in(address_component, ["neighborhood"]) || get_in(address_component, ["township"]),
      city:
        get_in(address_component, ["city"]) ||
          get_in(address_component, ["province"]),
      county: get_in(address_component, ["district"]),
      postcode: regeocode["postcode"],
      state: get_in(address_component, ["province"]),
      state_district: nil,
      country: get_in(address_component, ["country"]) || "中国",
      raw: regeocode
    }

    {:ok, address}
  end

  # 生成伪OSM ID：使用经纬度哈希
  # 格式：将经纬度四舍五入到6位小数(约10cm精度)后组合成整数
  defp generate_pseudo_osm_id(lat, lon) do
    lat_int = round(lat * 1_000_000)
    lon_int = round(lon * 1_000_000)

    # 使用Erlang的phash2生成稳定的哈希值
    :erlang.phash2({lat_int, lon_int}, 2_147_483_647)
  end

  defp api_key do
    case Application.get_env(:teslamate, :geocoder)[:amap_key] do
      nil ->
        raise """
        AMAP_API_KEY is not configured!

        To use Amap geocoder, please set the environment variable:
          AMAP_API_KEY=your-api-key

        Or change GEOCODER_PROVIDER back to 'osm' to use OpenStreetMap.
        """

      key ->
        key
    end
  end

  defp base_url do
    Application.get_env(:teslamate, :geocoder)[:amap_endpoint] ||
      "https://restapi.amap.com/v3"
  end

  defp log_level(%Tesla.Env{status: status}) when status >= 400, do: :warning
  defp log_level(%Tesla.Env{}), do: :info
end

