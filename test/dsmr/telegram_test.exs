defmodule DSMR.TelegramTest do
  use ExUnit.Case, async: true

  import DSMR.TelegramFixtures

  alias DSMR.{Measurement, MBusDevice, Telegram, Timestamp}

  doctest DSMR.Telegram
  doctest DSMR.OBIS

  describe "to_string/1" do
    test "minimal telegram with header and checksum only" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "1234"
      }

      result = Telegram.to_string(telegram)

      assert result == "/TEST\r\n\r\n!1234\r\n"
    end

    test "telegram with version field" do
      telegram = %Telegram{
        header: "ISk5\\2MT382-1000",
        checksum: "5106",
        version: "50"
      }

      result = Telegram.to_string(telegram)

      assert result == "/ISk5\\2MT382-1000\r\n\r\n1-3:0.2.8(50)\r\n!5106\r\n"
    end

    test "telegram with measurements" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "ABCD",
        electricity_delivered_1: %Measurement{value: 1234.567, unit: "kWh"},
        electricity_currently_delivered: %Measurement{value: 1.5, unit: "kW"}
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:1.8.1(001234.567*kWh)"
      # Actual power uses the F5(3) format: 2 integer digits, 3 decimals
      assert result =~ "1-0:1.7.0(01.500*kW)"
    end

    test "telegram with zero values" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "0000",
        electricity_delivered_1: %Measurement{value: 0.0, unit: "kWh"},
        electricity_currently_delivered: %Measurement{value: 0, unit: "kW"}
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:1.8.1(000000.000*kWh)"
      assert result =~ "1-0:1.7.0(00.000*kW)"
    end

    test "telegram with timestamp without DST" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "1111",
        measured_at: %Timestamp{
          value: ~N[2017-01-02 19:20:02],
          dst: nil
        }
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-0:1.0.0(170102192002)"
    end

    test "telegram with timestamp with DST" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "2222",
        measured_at: %Timestamp{
          value: ~N[2016-11-13 20:57:57],
          dst: "W"
        }
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-0:1.0.0(161113205757W)"
    end

    test "telegram with string fields" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "3333",
        equipment_id: "4B384547303034303436333935353037",
        electricity_tariff_indicator: "0002"
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-0:96.1.1(4B384547303034303436333935353037)"
      assert result =~ "0-0:96.14.0(0002)"
    end

    test "telegram with empty power failures log" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "4444",
        power_failures_log: []
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:99.97.0(0)(0-0:96.7.19)"
    end

    test "telegram with power failures log entries" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "5555",
        power_failures_log: [
          [
            %Timestamp{value: ~N[2000-01-04 18:03:20], dst: "W"},
            %Measurement{value: 237_126, unit: "s"}
          ],
          [
            %Timestamp{value: ~N[2000-01-01 00:00:01], dst: "W"},
            %Measurement{value: 2_147_583_646, unit: "s"}
          ]
        ]
      }

      result = Telegram.to_string(telegram)

      assert result =~
               "1-0:99.97.0(2)(0-0:96.7.19)(000104180320W)(237126*s)(000101000001W)(2147583646*s)"
    end

    test "telegram with single MBus device" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "6666",
        mbus_devices: [
          %MBusDevice{
            channel: 1,
            device_type: "003",
            equipment_id: "3232323241424344313233343536373839",
            last_reading_measured_at: %Timestamp{value: ~N[2017-01-02 16:10:05], dst: "W"},
            last_reading_value: %Measurement{value: 0.107, unit: "m3"}
          }
        ]
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-1:24.1.0(003)"
      assert result =~ "0-1:96.1.0(3232323241424344313233343536373839)"
      # M-Bus gas readings use the F8(3,3) format: 5 integer digits, 3 decimals
      assert result =~ "0-1:24.2.1(170102161005W)(00000.107*m3)"
    end

    test "telegram with multiple MBus devices" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "7777",
        mbus_devices: [
          %MBusDevice{
            channel: 1,
            device_type: "003",
            equipment_id: "1111"
          },
          %MBusDevice{
            channel: 2,
            device_type: "003",
            equipment_id: "2222"
          }
        ]
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-1:24.1.0(003)"
      assert result =~ "0-1:96.1.0(1111)"
      assert result =~ "0-2:24.1.0(003)"
      assert result =~ "0-2:96.1.0(2222)"
    end

    test "telegram with MBus device with valve position" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "8888",
        mbus_devices: [
          %MBusDevice{
            channel: 1,
            device_type: "3",
            equipment_id: "000000000000",
            valve_position: "1"
          }
        ]
      }

      result = Telegram.to_string(telegram)

      assert result =~ "0-1:24.4.0(1)"
    end

    for path <- fixture_paths() do
      @path path

      test "round-trip: #{Path.basename(path)} parses back to the same telegram" do
        {:ok, parsed} = DSMR.parse(File.read!(@path))

        assert parsed |> Telegram.to_string() |> DSMR.parse(checksum: false) == {:ok, parsed}
      end
    end

    test "round-trip: serialization reproduces the original telegram byte-for-byte" do
      original = fixture!("v50_round_trip")

      {:ok, parsed} = DSMR.parse(original, checksum: false)

      assert Telegram.to_string(parsed) == original
    end

    test "fields appear in correct order" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "9999",
        version: "50",
        equipment_id: "ABCD",
        electricity_delivered_1: %Measurement{value: 1.0, unit: "kWh"},
        voltage_l1: %Measurement{value: 230.0, unit: "V"}
      }

      result = Telegram.to_string(telegram)
      lines = String.split(result, "\r\n", trim: true)

      # Version should come before equipment_id
      version_idx = Enum.find_index(lines, &String.starts_with?(&1, "1-3:0.2.8"))
      equipment_idx = Enum.find_index(lines, &String.starts_with?(&1, "0-0:96.1.1"))

      assert version_idx < equipment_idx

      # electricity_delivered_1 should come before voltage_l1
      electricity_idx = Enum.find_index(lines, &String.starts_with?(&1, "1-0:1.8.1"))
      voltage_idx = Enum.find_index(lines, &String.starts_with?(&1, "1-0:32.7.0"))

      assert electricity_idx < voltage_idx
    end

    test "omits nil fields" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "AAAA",
        version: "50",
        equipment_id: nil,
        electricity_delivered_1: nil
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-3:0.2.8(50)"
      refute result =~ "0-0:96.1.1"
      refute result =~ "1-0:1.8.1"
    end

    test "omits empty string fields" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "BBBB",
        version: "50",
        equipment_id: ""
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-3:0.2.8(50)"
      refute result =~ "0-0:96.1.1"
    end

    test "handles Decimal values when present" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "DDDD",
        electricity_delivered_1: %Measurement{value: Decimal.new("1581.123"), unit: "kWh"}
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:1.8.1(001581.123*kWh)"
    end

    test "formats hand-built measurements with spec-defined field widths" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "EEEE",
        # F9(3,3): 6 integer digits, 3 decimals
        electricity_delivered_1: %Measurement{value: 1.0, unit: "kWh"},
        # F4(1,1): 3 integer digits, 1 decimal
        voltage_l1: %Measurement{value: 230.0, unit: "V"},
        # F3(0): 3 integer digits, no decimals
        phase_power_current_l1: %Measurement{value: 2, unit: "A"},
        # F5(3): 2 integer digits, 3 decimals
        currently_delivered_l1: %Measurement{value: 0.07, unit: "kW"}
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:1.8.1(000001.000*kWh)"
      assert result =~ "1-0:32.7.0(0230.0*V)"
      assert result =~ "1-0:31.7.0(002*A)"
      assert result =~ "1-0:21.7.0(00.070*kW)"
    end

    test "formats hand-built Decimal measurements with spec-defined field widths" do
      telegram = %Telegram{
        header: "TEST",
        checksum: "FFFF",
        voltage_l2: %Measurement{value: Decimal.new("230"), unit: "V"},
        phase_power_current_l2: %Measurement{value: Decimal.new("2"), unit: "A"}
      }

      result = Telegram.to_string(telegram)

      assert result =~ "1-0:52.7.0(0230.0*V)"
      assert result =~ "1-0:51.7.0(002*A)"
    end
  end

  describe "decode_octet_string/1" do
    test "decodes hex-encoded equipment id from a parsed telegram" do
      {:ok, parsed} = DSMR.parse(fixture!("v30_iskra_mt382"), checksum: false)

      assert Telegram.decode_octet_string(parsed.equipment_id) == {:ok, "K8EG004046395507"}
    end

    test "decodes lowercase hex" do
      assert Telegram.decode_octet_string("4b38") == {:ok, "K8"}
    end

    test "returns :error for non-hex input" do
      assert Telegram.decode_octet_string("XYZ") == :error
    end
  end

  describe "serialization edge cases" do
    test "does not recompute the checksum after a field is modified" do
      {:ok, telegram} = DSMR.parse("/TEST\r\n\r\n1-3:0.2.8(50)\r\n!2A99\r\n")

      result = Telegram.to_string(%{telegram | version: "42"})

      assert result =~ "1-3:0.2.8(42)"
      assert result =~ "!2A99"
    end
  end
end
