defmodule DSMRTest do
  use ExUnit.Case, async: true

  alias DSMR.{Measurement, Telegram, Timestamp}
  import DSMR.TelegramFixtures

  describe "parse/2" do
    test "with telegram v2.2" do
      telegram = fixture!("v22_iskra_mt382")

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "ISk5\\2MT382-1004",
                  checksum: "",
                  equipment_id: "00000000000000",
                  electricity_delivered_1: %Measurement{
                    unit: "kWh",
                    value: 1.001,
                    raw: "00001.001"
                  },
                  electricity_delivered_2: %Measurement{
                    unit: "kWh",
                    value: 1.001,
                    raw: "00001.001"
                  },
                  electricity_returned_1: %Measurement{
                    unit: "kWh",
                    value: 1.001,
                    raw: "00001.001"
                  },
                  electricity_returned_2: %Measurement{
                    unit: "kWh",
                    value: 1.001,
                    raw: "00001.001"
                  },
                  electricity_tariff_indicator: "0001",
                  electricity_currently_delivered: %Measurement{
                    unit: "kW",
                    value: 1.01,
                    raw: "0001.01"
                  },
                  electricity_currently_returned: %Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "0000.00"
                  },
                  actual_threshold_electricity: %Measurement{
                    unit: "kW",
                    value: 999.0,
                    raw: "0999.00"
                  },
                  actual_switch_position: "1",
                  text_message_code: nil,
                  text_message: nil,
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 1,
                      device_type: "3",
                      equipment_id: "000000000000",
                      valve_position: "1",
                      last_reading_measured_at: %Timestamp{
                        value: ~N[2016-11-07 19:00:00],
                        dst: nil
                      },
                      last_reading_value: %Measurement{
                        unit: "m3",
                        value: 1.001,
                        raw: "00001.001"
                      }
                    }
                  ]
                }}
    end

    test "with telegram v3.0" do
      telegram = fixture!("v30_iskra_mt382")

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "ISk5\\2MT382-1000",
                  checksum: "",
                  equipment_id: "4B384547303034303436333935353037",
                  electricity_delivered_1: %Measurement{
                    unit: "kWh",
                    value: 12345.678,
                    raw: "12345.678"
                  },
                  electricity_delivered_2: %Measurement{
                    unit: "kWh",
                    value: 12345.678,
                    raw: "12345.678"
                  },
                  electricity_returned_1: %Measurement{
                    unit: "kWh",
                    value: 12345.678,
                    raw: "12345.678"
                  },
                  electricity_returned_2: %Measurement{
                    unit: "kWh",
                    value: 12345.678,
                    raw: "12345.678"
                  },
                  electricity_tariff_indicator: "0002",
                  electricity_currently_delivered: %Measurement{
                    unit: "kW",
                    value: 1.19,
                    raw: "001.19"
                  },
                  electricity_currently_returned: %Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "000.00"
                  },
                  actual_threshold_electricity: %Measurement{unit: "A", value: 16, raw: "016"},
                  actual_switch_position: "1",
                  text_message_code: "303132333435363738",
                  text_message:
                    "303132333435363738393A3B3C3D3E3F303132333435363738393A3B3C3D3E3F303132333435363738393A3B3C3D3E3F303132333435363738393A3B3C3D3E3F303132333435363738393A3B3C3D3E3F",
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 1,
                      device_type: "03",
                      equipment_id: "3232323241424344313233343536373839",
                      valve_position: "1",
                      last_reading_measured_at: %Timestamp{
                        value: ~N[2009-02-12 16:00:00],
                        dst: nil
                      },
                      last_reading_value: %Measurement{
                        unit: "m3",
                        value: 1.001,
                        raw: "00001.001"
                      }
                    }
                  ]
                }}
    end

    test "with telegram v4.2" do
      telegram = fixture!("v42_kaifa")

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "KFM5KAIFA-METER",
                  version: "42",
                  measured_at: %Timestamp{value: ~N[2016-11-13 20:57:57], dst: "W"},
                  equipment_id: "3960221976967177082151037881335713",
                  electricity_delivered_1: %DSMR.Measurement{
                    value: 1581.123,
                    unit: "kWh",
                    raw: "001581.123"
                  },
                  electricity_delivered_2: %DSMR.Measurement{
                    value: 1435.706,
                    unit: "kWh",
                    raw: "001435.706"
                  },
                  electricity_returned_1: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kWh",
                    raw: "000000.000"
                  },
                  electricity_returned_2: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kWh",
                    raw: "000000.000"
                  },
                  electricity_tariff_indicator: "0002",
                  electricity_currently_delivered: %DSMR.Measurement{
                    value: 2.027,
                    unit: "kW",
                    raw: "02.027"
                  },
                  electricity_currently_returned: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kW",
                    raw: "00.000"
                  },
                  power_failures_count: "00015",
                  power_failures_long_count: "00007",
                  power_failures_log: [
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-04 18:03:20], dst: "W"},
                      %DSMR.Measurement{value: 237_126, unit: "s", raw: "0000237126"}
                    ],
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-01 00:00:01], dst: "W"},
                      %DSMR.Measurement{value: 2_147_583_646, unit: "s", raw: "2147583646"}
                    ],
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-02 00:00:03], dst: "W"},
                      %DSMR.Measurement{value: 2_317_482_647, unit: "s", raw: "2317482647"}
                    ]
                  ],
                  voltage_sags_l1_count: "00000",
                  voltage_sags_l2_count: "00000",
                  voltage_sags_l3_count: "00000",
                  voltage_swells_l1_count: "00000",
                  voltage_swells_l2_count: "00000",
                  voltage_swells_l3_count: "00000",
                  text_message_code: nil,
                  text_message: nil,
                  phase_power_current_l1: %DSMR.Measurement{value: 0, unit: "A", raw: "000"},
                  phase_power_current_l2: %DSMR.Measurement{value: 6, unit: "A", raw: "006"},
                  phase_power_current_l3: %DSMR.Measurement{value: 2, unit: "A", raw: "002"},
                  currently_delivered_l1: %DSMR.Measurement{
                    value: 0.17,
                    unit: "kW",
                    raw: "00.170"
                  },
                  currently_delivered_l2: %DSMR.Measurement{
                    value: 1.247,
                    unit: "kW",
                    raw: "01.247"
                  },
                  currently_delivered_l3: %DSMR.Measurement{
                    value: 0.209,
                    unit: "kW",
                    raw: "00.209"
                  },
                  currently_returned_l1: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kW",
                    raw: "00.000"
                  },
                  currently_returned_l2: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kW",
                    raw: "00.000"
                  },
                  currently_returned_l3: %DSMR.Measurement{
                    value: 0.0,
                    unit: "kW",
                    raw: "00.000"
                  },
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 1,
                      device_type: "003",
                      equipment_id: "4819243993373755377509728609491464",
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2016-11-29 20:00:00],
                        dst: "W"
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: 981.443,
                        unit: "m3",
                        raw: "00981.443"
                      }
                    }
                  ],
                  checksum: "6796"
                }}
    end

    test "with telegram v5.0" do
      telegram = fixture!("v50_iskra_mt382")

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "ISk5\\2MT382-1000",
                  checksum: "6EEE",
                  version: "50",
                  measured_at: %Timestamp{value: ~N[2017-01-02 19:20:02], dst: "W"},
                  equipment_id: "4B384547303034303436333935353037",
                  electricity_delivered_1: %Measurement{
                    unit: "kWh",
                    value: 4.426,
                    raw: "000004.426"
                  },
                  electricity_delivered_2: %Measurement{
                    unit: "kWh",
                    value: 2.399,
                    raw: "000002.399"
                  },
                  electricity_returned_1: %Measurement{
                    unit: "kWh",
                    value: 2.444,
                    raw: "000002.444"
                  },
                  electricity_returned_2: %Measurement{
                    unit: "kWh",
                    value: 0.0,
                    raw: "000000.000"
                  },
                  electricity_tariff_indicator: "0002",
                  electricity_currently_delivered: %Measurement{
                    unit: "kW",
                    value: 0.244,
                    raw: "00.244"
                  },
                  electricity_currently_returned: %Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "00.000"
                  },
                  power_failures_count: "00013",
                  power_failures_long_count: "00000",
                  power_failures_log: [],
                  voltage_sags_l1_count: "00000",
                  voltage_sags_l2_count: "00000",
                  voltage_sags_l3_count: "00000",
                  voltage_swells_l1_count: "00000",
                  voltage_swells_l2_count: "00000",
                  voltage_swells_l3_count: "00000",
                  phase_power_current_l1: %DSMR.Measurement{unit: "A", value: 0.48, raw: "0.48"},
                  phase_power_current_l2: %DSMR.Measurement{unit: "A", value: 0.44, raw: "0.44"},
                  phase_power_current_l3: %DSMR.Measurement{unit: "A", value: 0.86, raw: "0.86"},
                  currently_delivered_l1: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.07,
                    raw: "00.070"
                  },
                  currently_delivered_l2: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.032,
                    raw: "00.032"
                  },
                  currently_delivered_l3: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.142,
                    raw: "00.142"
                  },
                  currently_returned_l1: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "00.000"
                  },
                  currently_returned_l2: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "00.000"
                  },
                  currently_returned_l3: %DSMR.Measurement{
                    unit: "kW",
                    value: 0.0,
                    raw: "00.000"
                  },
                  voltage_l1: %DSMR.Measurement{unit: "V", value: 230.0, raw: "0230.0"},
                  voltage_l2: %DSMR.Measurement{unit: "V", value: 230.0, raw: "0230.0"},
                  voltage_l3: %DSMR.Measurement{unit: "V", value: 229.0, raw: "0229.0"},
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 1,
                      device_type: "003",
                      equipment_id: "3232323241424344313233343536373839",
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2017-01-02 16:10:05],
                        dst: "W"
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: 0.107,
                        unit: "m3",
                        raw: "00000.107"
                      }
                    },
                    %DSMR.MBusDevice{
                      channel: 2,
                      device_type: "003"
                    }
                  ]
                }}
    end

    test "with telegram v5.0 with an empty power failures log" do
      # Iskra AM550 sends `1-0:99.97.0()` when no long power failures are logged
      telegram = fixture!("v50_iskra_am550_empty_power_failures_log")

      assert {:ok, parsed} = DSMR.parse(telegram)

      assert %Telegram{
               header: "ISK5\\2M550E-1011",
               checksum: "4AED",
               version: "50",
               power_failures_count: "00004",
               power_failures_long_count: "00000",
               power_failures_log: [],
               voltage_sags_l1_count: "00002",
               electricity_delivered_1: %Measurement{value: 1234.567, unit: "kWh"}
             } = parsed

      serialized = Telegram.to_string(parsed)
      assert serialized =~ "1-0:99.97.0(0)(0-0:96.7.19)\r\n"
      assert {:ok, ^parsed} = DSMR.parse(serialized, checksum: false)
    end

    test "with empty telegram" do
      assert DSMR.parse("/empty\r\n\r\n!0039\r\n") ==
               {:ok, %Telegram{header: "empty", checksum: "0039"}}
    end

    test "with invalid telegram while lexing" do
      {:error, %DSMR.ParseError{message: message}} = DSMR.parse("invalid$foo", checksum: false)
      assert message =~ "unexpected character while parsing"
      assert message =~ "line 1"
    end

    test "with invalid telegram while parsing" do
      {:error, %DSMR.ParseError{message: message}} = DSMR.parse("invalid!foo", checksum: false)
      assert message =~ "unexpected token while parsing"
      assert message =~ "line 1"
    end

    test "with invalid checksum" do
      assert DSMR.parse("/foo\r\n\r\n1-3:0.2.8(42)\r\n!bar\r\n") ==
               {:error, %DSMR.ChecksumError{expected: "bar", actual: "7F91"}}
    end

    test "with invalid checksum but ignored" do
      assert DSMR.parse("/foo\r\n\r\n1-3:0.2.8(42)\r\n!bar\r\n", checksum: false) ==
               {:ok, %Telegram{header: "foo", version: "42", checksum: "bar"}}
    end

    test "with ! in header" do
      # The CRC covers everything up to the terminating "!", including
      # any "!" that appears in the header itself.
      telegram =
        Enum.join([
          "/ACME!MTR\r\n",
          "\r\n",
          "1-3:0.2.8(50)\r\n",
          "!689B\r\n"
        ])

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "ACME!MTR",
                  version: "50",
                  checksum: "689B"
                }}
    end

    test "with floats as decimals" do
      telegram = fixture!("v42_kaifa_power_failures")

      assert DSMR.parse(telegram, floats: :decimals) ==
               {:ok,
                %Telegram{
                  header: "KFM5KAIFA-METER",
                  version: "42",
                  electricity_delivered_1: %Measurement{
                    unit: "kWh",
                    value: Decimal.new("1581.123"),
                    raw: "001581.123"
                  },
                  electricity_returned_2: %Measurement{
                    unit: "kWh",
                    value: Decimal.new("0.000"),
                    raw: "000000.000"
                  },
                  electricity_currently_delivered: %Measurement{
                    unit: "kW",
                    value: Decimal.new("2.027"),
                    raw: "02.027"
                  },
                  electricity_currently_returned: %Measurement{
                    unit: "kW",
                    value: Decimal.new("0.000"),
                    raw: "00.000"
                  },
                  power_failures_count: "00015",
                  power_failures_log: [
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-04 18:03:20], dst: "W"},
                      %DSMR.Measurement{value: 237_126, unit: "s", raw: "0000237126"}
                    ],
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-01 00:00:01], dst: "W"},
                      %DSMR.Measurement{value: 2_147_583_646, unit: "s", raw: "2147583646"}
                    ],
                    [
                      %DSMR.Timestamp{value: ~N[2000-01-02 00:00:03], dst: "W"},
                      %DSMR.Measurement{value: 2_317_482_647, unit: "s", raw: "2317482647"}
                    ]
                  ],
                  currently_returned_l3: %DSMR.Measurement{
                    value: Decimal.new("0.000"),
                    unit: "kW",
                    raw: "00.000"
                  },
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 1,
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2016-11-29 20:00:00],
                        dst: "W"
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: Decimal.new("981.443"),
                        unit: "m3",
                        raw: "00981.443"
                      }
                    }
                  ],
                  checksum: "AA23"
                }}
    end
  end

  describe "multi-channel M-Bus support" do
    test "valve position works on channel 2" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-2:24.1.0(003)\r\n",
          "0-2:96.1.0(1234567890123456)\r\n",
          "0-2:24.2.1(230101120000W)(00123.456*m3)\r\n",
          "0-2:24.4.0(2)\r\n",
          "!C3A6\r\n"
        ])

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "TEST",
                  checksum: "C3A6",
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 2,
                      device_type: "003",
                      equipment_id: "1234567890123456",
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2023-01-01 12:00:00],
                        dst: "W"
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: 123.456,
                        unit: "m3",
                        raw: "00123.456"
                      },
                      valve_position: "2"
                    }
                  ]
                }}
    end

    test "legacy gas reading works on channel 3" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-3:24.1.0(003)\r\n",
          "0-3:96.1.0(9876543210987654)\r\n",
          "0-3:24.3.0(220615180000)(00)(60)(1)(0-3:24.2.1)(m3)\r\n",
          "(00456.789)\r\n",
          "!36A1\r\n"
        ])

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "TEST",
                  checksum: "36A1",
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 3,
                      device_type: "003",
                      equipment_id: "9876543210987654",
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2022-06-15 18:00:00],
                        dst: nil
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: 456.789,
                        unit: "m3",
                        raw: "00456.789"
                      }
                    }
                  ]
                }}
    end

    test "valve position and legacy gas reading work on channel 4" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-4:24.1.0(007)\r\n",
          "0-4:96.1.0(ABCD1234ABCD1234)\r\n",
          "0-4:24.3.0(211201090000)(00)(60)(1)(0-4:24.2.1)(m3)\r\n",
          "(00789.012)\r\n",
          "0-4:24.4.0(3)\r\n",
          "!5EE1\r\n"
        ])

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "TEST",
                  checksum: "5EE1",
                  mbus_devices: [
                    %DSMR.MBusDevice{
                      channel: 4,
                      device_type: "007",
                      equipment_id: "ABCD1234ABCD1234",
                      last_reading_measured_at: %DSMR.Timestamp{
                        value: ~N[2021-12-01 09:00:00],
                        dst: nil
                      },
                      last_reading_value: %DSMR.Measurement{
                        value: 789.012,
                        unit: "m3",
                        raw: "00789.012"
                      },
                      valve_position: "3"
                    }
                  ]
                }}
    end

    test "telegram with maximum allowed M-Bus devices (4 channels)" do
      telegram = max_mbus_telegram()

      assert {:ok, result} = DSMR.parse(telegram)
      assert length(result.mbus_devices) == 4
      assert Enum.at(result.mbus_devices, 0).channel == 1
      assert Enum.at(result.mbus_devices, 0).equipment_id == "1111111111111111"
      assert Enum.at(result.mbus_devices, 0).device_type == "003"
      assert Enum.at(result.mbus_devices, 1).channel == 2
      assert Enum.at(result.mbus_devices, 1).equipment_id == "2222222222222222"
      assert Enum.at(result.mbus_devices, 2).channel == 3
      assert Enum.at(result.mbus_devices, 2).device_type == "007"
      assert Enum.at(result.mbus_devices, 3).channel == 4
      assert Enum.at(result.mbus_devices, 3).equipment_id == "4444444444444444"
    end
  end

  describe "unknown OBIS codes" do
    test "are collected in unknown_fields" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "1-3:0.2.8(50)\r\n",
          "9-9:99.99.99(12345)\r\n",
          "8-8:88.88.88(678.90*kWh)\r\n",
          "!AD02\r\n"
        ])

      assert DSMR.parse(telegram) ==
               {:ok,
                %Telegram{
                  header: "TEST",
                  version: "50",
                  checksum: "AD02",
                  unknown_fields: [
                    {{9, 9, 99, 99, 99}, "12345"},
                    {{8, 8, 88, 88, 88}, %Measurement{unit: "kWh", value: 678.90, raw: "678.90"}}
                  ]
                }}
    end

    test "with several values are collected as a list" do
      telegram = "/TEST\r\n\r\n9-9:99.99.99(1)(0-0:96.7.19)(2*kWh)()\r\n!XXXX\r\n"

      assert {:ok, %Telegram{unknown_fields: [{{9, 9, 99, 99, 99}, values}]}} =
               DSMR.parse(telegram, checksum: false)

      assert values == [
               "1",
               {0, 0, 96, 7, 19},
               %Measurement{unit: "kWh", value: 2, raw: "2"},
               nil
             ]
    end

    test "are preserved in Telegram.to_string/1" do
      telegram = %Telegram{
        header: "TEST",
        version: "50",
        checksum: "ABCD",
        unknown_fields: [
          {{9, 9, 99, 99, 99}, "12345"},
          {{8, 8, 88, 88, 88}, %Measurement{unit: "kWh", value: 678.90}}
        ]
      }

      result = Telegram.to_string(telegram)

      assert result =~ "9-9:99.99.99(12345)"
      assert result =~ "8-8:88.88.88(000678.9*kWh)"
    end
  end

  describe "parse!/2" do
    test "with valid telegram" do
      assert DSMR.parse!("/empty\r\n\r\n!0039\r\n") ==
               %Telegram{header: "empty", checksum: "0039"}
    end

    test "with invalid telegram" do
      error =
        assert_raise DSMR.ParseError, fn ->
          DSMR.parse!("invalid", checksum: false)
        end

      assert error.message =~ "unexpected token while parsing"
      assert error.message =~ "line 1"
    end

    test "with power failure log count mismatch" do
      telegram =
        Enum.join(
          [
            "/KFM5KAIFA-METER\r\n",
            "\r\n",
            "0-0:1.0.0(170102192002W)\r\n",
            # Claim 5 events but only provide 3 (6 data items = 3 pairs)
            "1-0:99.97.0(5)(0-0:96.7.19)(000104180320W)(0000237126*s)(000101000001W)(2147583646*s)(000102000003W)(2317482647*s)\r\n",
            "!AA23\r\n"
          ],
          ""
        )

      error =
        assert_raise DSMR.ParseError, fn ->
          DSMR.parse!(telegram, checksum: false)
        end

      assert error.message ==
               "power failures log count mismatch: expected 5 events, got 3"
    end
  end

  describe "truncated and incomplete telegrams" do
    test "telegram missing final CRLF after checksum is rejected" do
      telegram = truncated_telegram(:no_final_crlf)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "telegram with header but empty checksum" do
      telegram = checksum_format_telegram(:empty)
      # The fixture declares a DSMR version (4.0+), so a checksum is mandatory
      assert {:error, %DSMR.ChecksumError{expected: ""}} = DSMR.parse(telegram)

      assert {:ok, %Telegram{header: "TEST", checksum: ""}} =
               DSMR.parse(telegram, checksum: false)
    end

    test "telegram cut off mid-line" do
      telegram = truncated_telegram(:mid_line)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "telegram cut off mid-OBIS code" do
      telegram = truncated_telegram(:mid_obis)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "telegram cut off mid-measurement value" do
      telegram = truncated_telegram(:mid_measurement)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "telegram with body but no checksum delimiter" do
      telegram = truncated_telegram(:no_delimiter)
      # Parser expects checksum delimiter
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "partial M-Bus device (only device_type, no reading)" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-1:24.1.0(003)\r\n",
          "!E2B3\r\n"
        ])

      assert {:ok, result} = DSMR.parse(telegram, checksum: false)
      assert length(result.mbus_devices) == 1
      assert hd(result.mbus_devices).device_type == "003"
      assert hd(result.mbus_devices).equipment_id == nil
    end

    test "incomplete power failures log with odd number of attributes" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          # Claim 2 events but only provide 1.5 (3 items instead of 4)
          "1-0:99.97.0(2)(0-0:96.7.19)(000104180320W)(0000237126*s)(000101000001W)\r\n",
          "!AA23\r\n"
        ])

      error =
        assert_raise DSMR.ParseError, fn ->
          DSMR.parse!(telegram, checksum: false)
        end

      assert error.message =~ "power failures log count mismatch"
    end
  end

  describe "malformed OBIS codes" do
    test "OBIS with alphabetic characters is rejected" do
      telegram = "/TEST\r\n\r\nA-0:1.8.1(123.45*kWh)\r\n!AA23\r\n"
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "OBIS with missing segments" do
      telegram = "/TEST\r\n\r\n1-0:1.8(123.45*kWh)\r\n!AA23\r\n"
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "OBIS with extra segments" do
      telegram = "/TEST\r\n\r\n1-0-2:1.8.1.0(123.45*kWh)\r\n!AA23\r\n"
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "OBIS with very large numbers" do
      telegram = "/TEST\r\n\r\n999-999:999.999.999(12345)\r\n!AA23\r\n"
      assert {:ok, result} = DSMR.parse(telegram, checksum: false)
      assert result.unknown_fields == [{{999, 999, 999, 999, 999}, "12345"}]
    end
  end

  describe "invalid measurement values" do
    test "measurement with invalid float (multiple decimals)" do
      telegram = invalid_measurement_telegram(:multiple_decimals)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "measurement without unit" do
      telegram = "/TEST\r\n\r\n1-0:1.8.1(123.45*)\r\n!AA23\r\n"
      # Parser requires a unit after the asterisk
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "measurement without asterisk" do
      telegram = invalid_measurement_telegram(:no_asterisk)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "measurement with empty value" do
      telegram = invalid_measurement_telegram(:empty_value)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end
  end

  describe "invalid timestamps" do
    test "timestamp with invalid month (13)" do
      telegram = invalid_timestamp_telegram(:invalid_month)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end

    test "timestamp with invalid day (32)" do
      telegram = invalid_timestamp_telegram(:invalid_day)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end

    test "timestamp with invalid hour (24)" do
      telegram = invalid_timestamp_telegram(:invalid_hour)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end

    test "timestamp with invalid minute (60)" do
      telegram = invalid_timestamp_telegram(:invalid_minute)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end

    test "timestamp with invalid second (60)" do
      telegram = invalid_timestamp_telegram(:invalid_second)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end

    test "timestamp too short" do
      telegram = invalid_timestamp_telegram(:too_short)

      assert {:error, %DSMR.ParseError{message: message}} =
               DSMR.parse(telegram, checksum: false)

      assert message =~ "missing DST marker"
    end

    test "timestamp missing the DST marker" do
      telegram = invalid_timestamp_telegram(:missing_dst)

      assert {:error, %DSMR.ParseError{message: message}} =
               DSMR.parse(telegram, checksum: false)

      assert message =~ "missing DST marker"
    end

    test "timestamp with lowercase DST marker" do
      telegram = invalid_timestamp_telegram(:lowercase_dst)

      assert {:error, %DSMR.ParseError{message: message}} =
               DSMR.parse(telegram, checksum: false)

      assert message =~ "missing DST marker"
    end

    test "M-Bus reading timestamp missing the DST marker parses as legacy timestamp" do
      # Legacy meters (DSMR 2.2/3.0) emit M-Bus timestamps without a DST
      # marker; these become a Timestamp with a nil dst instead of a string.
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-1:24.2.1(170102161005)(00000.107*m3)\r\n",
          "!XXXX\r\n"
        ])

      assert {:ok, %Telegram{mbus_devices: [device]}} = DSMR.parse(telegram, checksum: false)

      assert device.last_reading_measured_at == %Timestamp{
               value: ~N[2017-01-02 16:10:05],
               dst: nil
             }
    end

    test "M-Bus reading with a malformed timestamp" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-1:24.2.1(ABCDEF)(00000.107*m3)\r\n",
          "!XXXX\r\n"
        ])

      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "timestamp too long" do
      telegram = invalid_timestamp_telegram(:too_long)
      # Too long timestamp causes parsing error
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "timestamp February 30th (invalid date)" do
      telegram = invalid_timestamp_telegram(:feb_30)

      assert_raise DSMR.ParseError, fn ->
        DSMR.parse!(telegram, checksum: false)
      end
    end
  end

  describe "malformed structure" do
    test "float too large for a native float" do
      telegram = "/TEST\r\n\r\n1-0:1.8.1(#{String.duplicate("9", 400)}.0*kWh)\r\n!XXXX\r\n"

      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "legacy gas reading without a decimal value" do
      telegram =
        "/TEST\r\n\r\n0-1:24.3.0(220615180000)(00)(60)(1)(0-1:24.2.1)(m3)\r\n(abc)\r\n!XXXX\r\n"

      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "lenient power failures log with half an event" do
      telegram = "/TEST\r\n\r\n1-0:99.97.0(1)(0-0:96.7.19)(000104180320W)\r\n!XXXX\r\n"

      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false, lenient: true)
    end

    test "value of the wrong type for its field" do
      for line <- [
            "1-3:0.2.8(1.5*kWh)",
            "0-0:96.1.1(170102192002W)",
            "1-0:1.8.1(abc)",
            "0-1:24.1.0(1*m3)",
            "0-1:24.2.1(170102161005W)(abc)"
          ] do
        telegram = "/TEST\r\n\r\n#{line}\r\n!XXXX\r\n"

        assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false), line
      end
    end

    test "known field with more than one value" do
      telegram = "/TEST\r\n\r\n1-0:1.8.1(1*kWh)(2*kWh)\r\n!XXXX\r\n"

      assert {:error, %DSMR.ParseError{message: message}} = DSMR.parse(telegram, checksum: false)
      assert message =~ "electricity_delivered_1"
    end

    test "attribute without opening parenthesis" do
      telegram = malformed_structure_telegram(:no_opening_paren)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "attribute without closing parenthesis" do
      telegram = malformed_structure_telegram(:no_closing_paren)
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "empty attributes" do
      telegram = malformed_structure_telegram(:empty_attrs)

      assert {:ok, %Telegram{electricity_delivered_1: nil}} =
               DSMR.parse(telegram, checksum: false)
    end
  end

  describe "checksum format variations" do
    test "lowercase checksum" do
      assert {:ok, %Telegram{checksum: "2a99"}} = DSMR.parse(basic_telegram("2a99"))
    end

    test "empty checksum is accepted without a declared DSMR version" do
      telegram = "/TEST\r\n\r\n0-0:96.14.0(0001)\r\n!\r\n"
      assert {:ok, %Telegram{version: nil, checksum: ""}} = DSMR.parse(telegram)
    end
  end

  describe "checksum validation scenarios" do
    test "checksum after modifying a single character" do
      telegram = String.replace(basic_telegram(), "50", "51")
      assert {:error, %DSMR.ChecksumError{}} = DSMR.parse(telegram)
    end
  end

  describe "M-Bus device edge cases" do
    test "M-Bus devices out of order (channel 3, then 1, then 2)" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "0-3:24.1.0(003)\r\n",
          "0-3:96.1.0(3333)\r\n",
          "0-1:24.1.0(003)\r\n",
          "0-1:96.1.0(1111)\r\n",
          "0-2:24.1.0(003)\r\n",
          "0-2:96.1.0(2222)\r\n",
          "!AA23\r\n"
        ])

      assert {:ok, result} = DSMR.parse(telegram, checksum: false)
      # Should be sorted by channel
      assert Enum.map(result.mbus_devices, & &1.channel) == [1, 2, 3]
    end
  end

  describe "numeric precision tests" do
    test "Decimal mode with very high precision" do
      telegram = "/TEST\r\n\r\n1-0:1.8.1(000123.123456789012345*kWh)\r\n!AA23\r\n"
      assert {:ok, result} = DSMR.parse(telegram, checksum: false, floats: :decimals)

      assert Decimal.equal?(
               result.electricity_delivered_1.value,
               Decimal.new("123.123456789012345")
             )
    end
  end

  describe "header variations" do
    test "header with spaces" do
      telegram = header_variation_telegram("TEST METER")
      assert {:ok, %Telegram{header: "TEST METER"}} = DSMR.parse(telegram, checksum: false)
    end

    test "header with non-ASCII characters" do
      telegram = header_variation_telegram("MÉTER")
      assert {:ok, %Telegram{header: "MÉTER"}} = DSMR.parse(telegram, checksum: false)
    end

    test "header with special characters" do
      telegram = header_variation_telegram("TEST-METER_v1.0")

      assert {:ok, %Telegram{header: "TEST-METER_v1.0"}} =
               DSMR.parse(telegram, checksum: false)
    end
  end

  describe "lenient parsing" do
    test "LF-only line endings parse with checksum validation" do
      telegram = line_ending_telegram(:lf_only)

      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram)

      assert {:ok, %Telegram{version: "50", checksum: "2A99"}} =
               DSMR.parse(telegram, lenient: true)
    end

    test "power failures log count mismatch is accepted" do
      telegram =
        Enum.join([
          "/TEST\r\n",
          "\r\n",
          "1-0:99.97.0(2)(0-0:96.7.19)(000104180320W)(0000237126*s)\r\n",
          "!XXXX\r\n"
        ])

      assert {:error, %DSMR.ParseError{message: message}} = DSMR.parse(telegram, checksum: false)
      assert message =~ "count mismatch"

      assert {:ok, %Telegram{power_failures_log: [[timestamp, duration]]}} =
               DSMR.parse(telegram, checksum: false, lenient: true)

      assert timestamp == %Timestamp{value: ~N[2000-01-04 18:03:20], dst: "W"}
      assert duration.value == 237_126
    end

    test "well-formed telegram parses identically with and without lenient" do
      telegram = basic_telegram()

      assert DSMR.parse(telegram) == DSMR.parse(telegram, lenient: true)
    end
  end

  describe "line ending variations" do
    test "mixed line endings (CRLF and LF)" do
      telegram = line_ending_telegram(:mixed)
      # Parser requires consistent CRLF, mixed should fail
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end

    test "extra blank lines between data" do
      telegram = line_ending_telegram(:extra_blanks)
      # Parser doesn't tolerate extra blank lines
      assert {:error, %DSMR.ParseError{}} = DSMR.parse(telegram, checksum: false)
    end
  end
end
