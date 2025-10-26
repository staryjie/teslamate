defmodule TeslaMate.Locations.CoordinateConverter do
  @moduledoc """
  坐标系转换工具
  
  ## 坐标系统说明
  
  - **WGS84**: 世界大地测量系统，GPS使用的标准坐标系，Tesla API返回此坐标
  - **GCJ02**: 中国国家测绘局制定的加密坐标系（火星坐标），高德、腾讯地图使用
  - **BD09**: 百度坐标系，百度地图使用（本模块暂不支持）
  
  ## 转换精度
  
  WGS84与GCJ02的偏移量约为几十到几百米，在城市定位中需要进行转换。
  
  ## 参考
  
  转换算法基于开源实现：
  - https://github.com/googollee/eviltransform
  - https://github.com/wandergis/coordtransform
  """

  @pi :math.pi()
  @a 6378245.0
  @ee 0.00669342162296594323

  @doc """
  判断坐标是否在中国大陆范围内
  
  ## 示例
  
      iex> CoordinateConverter.in_china?(39.9, 116.4)
      true
      
      iex> CoordinateConverter.in_china?(1.0, 104.0)
      false
  """
  def in_china?(lat, lon) do
    lon >= 72.004 and lon <= 137.8347 and
      lat >= 0.8293 and lat <= 55.8271
  end

  @doc """
  WGS84坐标转GCJ02坐标（火星坐标）
  
  Tesla车辆返回的GPS坐标是WGS84，需要转换为GCJ02才能在高德地图上准确定位。
  
  ## 参数
  
    - lat: WGS84纬度
    - lon: WGS84经度
  
  ## 返回值
  
    - {gcj_lat, gcj_lon}: GCJ02坐标
  
  ## 示例
  
      iex> CoordinateConverter.wgs84_to_gcj02(39.908823, 116.397470)
      {39.91022, 116.40396}
  """
  def wgs84_to_gcj02(lat, lon) do
    # 如果不在中国大陆范围内，不进行转换
    if not in_china?(lat, lon) do
      {lat, lon}
    else
      {d_lat, d_lon} = transform(lon - 105.0, lat - 35.0)

      rad_lat = lat / 180.0 * @pi
      magic = :math.sin(rad_lat)
      magic = 1 - @ee * magic * magic
      sqrt_magic = :math.sqrt(magic)

      d_lat = d_lat * 180.0 / ((@a * (1 - @ee)) / (magic * sqrt_magic) * @pi)
      d_lon = d_lon * 180.0 / (@a / sqrt_magic * :math.cos(rad_lat) * @pi)

      gcj_lat = lat + d_lat
      gcj_lon = lon + d_lon

      {gcj_lat, gcj_lon}
    end
  end

  @doc """
  GCJ02坐标转WGS84坐标
  
  用于将高德地图的坐标转换回GPS标准坐标。
  
  ## 参数
  
    - lat: GCJ02纬度
    - lon: GCJ02经度
  
  ## 返回值
  
    - {wgs_lat, wgs_lon}: WGS84坐标
  """
  def gcj02_to_wgs84(lat, lon) do
    if not in_china?(lat, lon) do
      {lat, lon}
    else
      {d_lat, d_lon} = transform(lon - 105.0, lat - 35.0)

      rad_lat = lat / 180.0 * @pi
      magic = :math.sin(rad_lat)
      magic = 1 - @ee * magic * magic
      sqrt_magic = :math.sqrt(magic)

      d_lat = d_lat * 180.0 / ((@a * (1 - @ee)) / (magic * sqrt_magic) * @pi)
      d_lon = d_lon * 180.0 / (@a / sqrt_magic * :math.cos(rad_lat) * @pi)

      wgs_lat = lat - d_lat
      wgs_lon = lon - d_lon

      {wgs_lat, wgs_lon}
    end
  end

  # 坐标转换的核心算法
  defp transform(lon, lat) do
    lat_ret =
      -100.0 + 2.0 * lon + 3.0 * lat + 0.2 * lat * lat + 0.1 * lon * lat +
        0.2 * :math.sqrt(abs(lon))

    lat_ret =
      lat_ret + (20.0 * :math.sin(6.0 * lon * @pi) + 20.0 * :math.sin(2.0 * lon * @pi)) * 2.0 / 3.0

    lat_ret =
      lat_ret + (20.0 * :math.sin(lat * @pi) + 40.0 * :math.sin(lat / 3.0 * @pi)) * 2.0 / 3.0

    lat_ret =
      lat_ret +
        (160.0 * :math.sin(lat / 12.0 * @pi) + 320.0 * :math.sin(lat * @pi / 30.0)) * 2.0 / 3.0

    lon_ret = 300.0 + lon + 2.0 * lat + 0.1 * lon * lon + 0.1 * lon * lat + 0.1 * :math.sqrt(abs(lon))

    lon_ret =
      lon_ret + (20.0 * :math.sin(6.0 * lon * @pi) + 20.0 * :math.sin(2.0 * lon * @pi)) * 2.0 / 3.0

    lon_ret =
      lon_ret + (20.0 * :math.sin(lon * @pi) + 40.0 * :math.sin(lon / 3.0 * @pi)) * 2.0 / 3.0

    lon_ret =
      lon_ret +
        (150.0 * :math.sin(lon / 12.0 * @pi) + 300.0 * :math.sin(lon / 30.0 * @pi)) * 2.0 / 3.0

    {lat_ret, lon_ret}
  end
end

