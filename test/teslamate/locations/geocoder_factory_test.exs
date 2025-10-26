defmodule TeslaMate.Locations.GeocoderFactoryTest do
  use ExUnit.Case, async: false

  alias TeslaMate.Locations.{GeocoderFactory, Geocoder, GeocoderAmap, GeocoderDual}

  describe "get_geocoder/0" do
    test "returns Geocoder when provider is osm" do
      Application.put_env(:teslamate, :geocoder, provider: "osm")
      assert GeocoderFactory.get_geocoder() == Geocoder
    end

    test "returns Geocoder when provider is not set" do
      Application.delete_env(:teslamate, :geocoder)
      assert GeocoderFactory.get_geocoder() == Geocoder
    end

    test "returns GeocoderAmap when provider is amap and key is set" do
      Application.put_env(:teslamate, :geocoder,
        provider: "amap",
        amap_key: "test_key_12345678901234567890"
      )

      assert GeocoderFactory.get_geocoder() == GeocoderAmap
    end

    test "returns GeocoderDual when provider is dual and key is set" do
      Application.put_env(:teslamate, :geocoder,
        provider: "dual",
        amap_key: "test_key_12345678901234567890"
      )

      assert GeocoderFactory.get_geocoder() == GeocoderDual
    end

    test "raises error when provider is amap but key is missing" do
      Application.put_env(:teslamate, :geocoder, provider: "amap", amap_key: nil)

      assert_raise RuntimeError, ~r/AMAP_API_KEY is required/, fn ->
        GeocoderFactory.get_geocoder()
      end
    end

    test "returns Geocoder and warns for unknown provider" do
      Application.put_env(:teslamate, :geocoder, provider: "unknown")
      assert GeocoderFactory.get_geocoder() == Geocoder
    end
  end

  describe "validate_config/0" do
    test "returns :ok for valid osm config" do
      Application.put_env(:teslamate, :geocoder, provider: "osm")
      assert GeocoderFactory.validate_config() == :ok
    end

    test "returns :ok for valid amap config" do
      Application.put_env(:teslamate, :geocoder,
        provider: "amap",
        amap_key: "test_key"
      )

      assert GeocoderFactory.validate_config() == :ok
    end

    test "returns error when amap key is missing" do
      Application.put_env(:teslamate, :geocoder, provider: "amap", amap_key: nil)
      assert GeocoderFactory.validate_config() == {:error, :missing_amap_key}
    end

    test "returns error when amap key is empty" do
      Application.put_env(:teslamate, :geocoder, provider: "amap", amap_key: "")
      assert GeocoderFactory.validate_config() == {:error, :empty_amap_key}
    end

    test "returns error for unknown provider" do
      Application.put_env(:teslamate, :geocoder, provider: "invalid")
      assert {:error, {:unknown_provider, _}} = GeocoderFactory.validate_config()
    end
  end

  describe "provider_info/0" do
    test "returns correct info for osm provider" do
      Application.put_env(:teslamate, :geocoder, provider: "osm")
      info = GeocoderFactory.provider_info()

      assert info.provider == :osm
      assert info.requires_key == false
      assert info.coverage == :global
    end

    test "returns correct info for amap provider" do
      Application.put_env(:teslamate, :geocoder,
        provider: "amap",
        amap_key: "test_key"
      )

      info = GeocoderFactory.provider_info()

      assert info.provider == :amap
      assert info.requires_key == true
      assert info.key_configured == true
      assert info.coverage == :china
    end

    test "returns correct info for dual provider" do
      Application.put_env(:teslamate, :geocoder,
        provider: "dual",
        amap_key: "test_key"
      )

      info = GeocoderFactory.provider_info()

      assert info.provider == :dual
      assert info.requires_key == true
      assert info.coverage == :global
    end
  end
end

