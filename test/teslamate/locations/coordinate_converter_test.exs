defmodule TeslaMate.Locations.CoordinateConverterTest do
  use ExUnit.Case, async: true

  alias TeslaMate.Locations.CoordinateConverter

  describe "in_china?/2" do
    test "returns true for coordinates in mainland China" do
      # Beijing
      assert CoordinateConverter.in_china?(39.9, 116.4)
      # Shanghai
      assert CoordinateConverter.in_china?(31.2, 121.5)
      # Guangzhou
      assert CoordinateConverter.in_china?(23.1, 113.3)
    end

    test "returns false for coordinates outside China" do
      # Tokyo
      refute CoordinateConverter.in_china?(35.7, 139.7)
      # New York
      refute CoordinateConverter.in_china?(40.7, -74.0)
      # Singapore
      refute CoordinateConverter.in_china?(1.3, 103.8)
    end

    test "returns false for coordinates in ocean" do
      refute CoordinateConverter.in_china?(0, 0)
    end
  end

  describe "wgs84_to_gcj02/2" do
    test "converts WGS84 coordinates to GCJ02 in China" do
      # Test with known coordinates
      # WGS84: 39.908823, 116.397470 (Tiananmen Square)
      {gcj_lat, gcj_lon} = CoordinateConverter.wgs84_to_gcj02(39.908823, 116.397470)

      # The difference should be within expected range (typically 50-500 meters)
      assert abs(gcj_lat - 39.908823) > 0.0001
      assert abs(gcj_lat - 39.908823) < 0.01
      assert abs(gcj_lon - 116.397470) > 0.0001
      assert abs(gcj_lon - 116.397470) < 0.01

      # Converted coordinates should still be in Beijing area
      assert gcj_lat > 39.9 and gcj_lat < 40.0
      assert gcj_lon > 116.3 and gcj_lon < 116.5
    end

    test "does not convert coordinates outside China" do
      # Coordinates outside China should remain unchanged
      {lat, lon} = CoordinateConverter.wgs84_to_gcj02(35.7, 139.7)
      assert lat == 35.7
      assert lon == 139.7
    end

    test "round trip conversion should be approximately reversible" do
      original_lat = 31.230416
      original_lon = 121.473701

      {gcj_lat, gcj_lon} = CoordinateConverter.wgs84_to_gcj02(original_lat, original_lon)
      {wgs_lat, wgs_lon} = CoordinateConverter.gcj02_to_wgs84(gcj_lat, gcj_lon)

      # Should be close to original (within ~10 meters)
      assert abs(wgs_lat - original_lat) < 0.0001
      assert abs(wgs_lon - original_lon) < 0.0001
    end
  end

  describe "gcj02_to_wgs84/2" do
    test "converts GCJ02 coordinates to WGS84 in China" do
      # Use a known GCJ02 coordinate
      {wgs_lat, wgs_lon} = CoordinateConverter.gcj02_to_wgs84(39.91, 116.40)

      # Should produce valid WGS84 coordinates
      assert wgs_lat > 39.9 and wgs_lat < 40.0
      assert wgs_lon > 116.3 and wgs_lon < 116.5
    end

    test "does not convert coordinates outside China" do
      {lat, lon} = CoordinateConverter.gcj02_to_wgs84(35.7, 139.7)
      assert lat == 35.7
      assert lon == 139.7
    end
  end
end

