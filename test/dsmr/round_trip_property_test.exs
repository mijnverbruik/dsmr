defmodule DSMR.RoundTripPropertyTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias DSMR.{Measurement, MBusDevice, OBIS, Telegram, Timestamp}

  @seconds_in_range NaiveDateTime.diff(~N[2099-12-31 23:59:59], ~N[2000-01-01 00:00:00])

  property "parsing a serialized telegram returns the original telegram" do
    check all telegram <- telegram() do
      assert telegram |> Telegram.to_string() |> DSMR.parse(checksum: false) == {:ok, telegram}
    end
  end

  defp telegram do
    gen all header <- string(:ascii, min_length: 1),
            checksum <- string([?0..?9, ?A..?F], max_length: 4),
            fields <- fixed_map(Map.new(OBIS.field_definitions(), &field/1)),
            mbus_devices <- fixed_list(for channel <- 1..4, do: optional(mbus_device(channel))),
            unknown_fields <- list_of(unknown_field(), max_length: 3) do
      struct!(
        Telegram,
        Map.merge(fields, %{
          header: header,
          checksum: checksum,
          mbus_devices: Enum.reject(mbus_devices, &is_nil/1),
          unknown_fields: unknown_fields
        })
      )
    end
  end

  defp field({name, {_obis, :string}}), do: {name, optional(text())}
  defp field({name, {_obis, :timestamp}}), do: {name, optional(timestamp(["W", "S"]))}
  defp field({name, {_obis, {:measurement, _format}}}), do: {name, optional(measurement())}

  defp field({name, {_obis, :power_failures_log}}) do
    event = fixed_list([timestamp(["W", "S"]), measurement()])
    {name, optional(list_of(event, max_length: 3))}
  end

  defp mbus_device(channel) do
    reading = optional(tuple({timestamp(["W", "S", nil]), measurement()}))

    gen all device_type <- optional(text()),
            equipment_id <- optional(text()),
            valve_position <- optional(text()),
            reading <- reading,
            # a device without any value serializes to nothing
            device_type || equipment_id || valve_position || reading do
      {measured_at, value} = reading || {nil, nil}

      %MBusDevice{
        channel: channel,
        device_type: device_type,
        equipment_id: equipment_id,
        valve_position: valve_position,
        last_reading_measured_at: measured_at,
        last_reading_value: value
      }
    end
  end

  # No known OBIS code has a third group above 99, so these never collide.
  defp unknown_field do
    group = integer(0..255)
    obis = tuple({group, group, group, group, group})
    value = one_of([constant(nil), text(), measurement(), timestamp(["W", "S"]), obis])
    values = one_of([value, list_of(value, min_length: 2, max_length: 3)])

    tuple({tuple({group, group, integer(100..255), group, group}), values})
  end

  defp optional(generator), do: one_of([constant(nil), generator])

  # 12+ digits followed by W or S is a timestamp to the lexer, in any field.
  defp text do
    string(:alphanumeric, min_length: 1, max_length: 34)
    |> filter(&(not String.match?(&1, ~r/^\d{12,}[WS]$/)))
  end

  defp timestamp(dst_markers) do
    gen all seconds <- integer(0..@seconds_in_range),
            dst <- member_of(dst_markers) do
      %Timestamp{value: NaiveDateTime.add(~N[2000-01-01 00:00:00], seconds), dst: dst}
    end
  end

  # Mirrors a parsed measurement: `raw` is the telegram text, `value` its number.
  defp measurement do
    gen all int <- digits(10),
            decimals <- optional(digits(3)),
            unit <- member_of(~w(kWh kW V A m3 s)) do
      if decimals do
        raw = int <> "." <> decimals
        %Measurement{value: String.to_float(raw), unit: unit, raw: raw}
      else
        %Measurement{value: String.to_integer(int), unit: unit, raw: int}
      end
    end
  end

  defp digits(max_length), do: string(?0..?9, min_length: 1, max_length: max_length)
end
