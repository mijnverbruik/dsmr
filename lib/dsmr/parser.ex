defmodule DSMR.Parser do
  @moduledoc false

  alias DSMR.{MBusDevice, Measurement, OBIS, ParseError, Telegram, Timestamp}

  @power_failure_event OBIS.power_failure_event()

  @type opts() :: %{floats: :native | :decimals, lenient: boolean()}

  @spec parse(binary(), opts()) :: {:ok, Telegram.t()} | {:error, ParseError.t()}
  def parse(input, opts) do
    with {:ok, tokens, _end_line} <- :dsmr_lexer.string(:binary.bin_to_list(input)),
         {:ok, {header, checksum, objects}} <- :dsmr_parser.parse(tokens) do
      {:ok, build_telegram(header, checksum, objects, opts)}
    else
      {:error, {line, :dsmr_lexer, reason}, _end_line} ->
        detail = :dsmr_lexer.format_error(reason)
        error!("unexpected character while parsing (line #{line}: #{detail})")

      {:error, {line, :dsmr_parser, message}} ->
        error!("unexpected token while parsing (line #{line}: #{message})")
    end
  catch
    {:dsmr_parse_error, message} -> {:error, %ParseError{message: message}}
  end

  defp error!(message), do: throw({:dsmr_parse_error, message})

  defp build_telegram(header, checksum, objects, opts) do
    telegram = %Telegram{header: header, checksum: checksum}

    {telegram, devices} =
      Enum.reduce(objects, {telegram, %{}}, fn {code, attrs}, {telegram, devices} ->
        case OBIS.lookup(code) do
          {:telegram, field, type} ->
            {Map.replace!(telegram, field, field_value(type, field, attrs, opts)), devices}

          {:mbus, channel, field} ->
            device = Map.get(devices, channel, %MBusDevice{channel: channel})
            {telegram, Map.put(devices, channel, put_mbus_field(device, field, attrs, opts))}

          nil ->
            unknown = {List.to_tuple(code), unknown_value(attrs, opts)}
            {%{telegram | unknown_fields: [unknown | telegram.unknown_fields]}, devices}
        end
      end)

    %{
      telegram
      | mbus_devices: devices |> Map.values() |> Enum.sort_by(& &1.channel),
        unknown_fields: Enum.reverse(telegram.unknown_fields)
    }
  end

  # Some DSMR 5 meters (e.g. Iskra AM550) send `1-0:99.97.0()` when no long
  # power failures have been logged.
  defp field_value(:power_failures_log, _field, [nil], _opts), do: []

  defp field_value(:power_failures_log, _field, attrs, opts) do
    with [{:string, count}, {:obis, @power_failure_event} | events] <- attrs,
         {count, ""} <- Integer.parse(count) do
      actual_count = div(length(events), 2)

      # Some meters declare an event count that does not match the log.
      if actual_count != count and not opts.lenient do
        error!("power failures log count mismatch: expected #{count} events, got #{actual_count}")
      end

      if rem(length(events), 2) != 0, do: error!("malformed power failures log")

      events
      |> Enum.map(&value(&1, opts))
      |> Enum.chunk_every(2)
    else
      _ -> error!("malformed power failures log")
    end
  end

  defp field_value(type, field, attrs, opts) do
    typed(type, field, single_value(field, attrs, opts))
  end

  defp typed(:string, _field, value) when is_binary(value) or is_nil(value), do: value
  defp typed({:measurement, _format}, _field, %Measurement{} = value), do: value
  defp typed({:measurement, _format}, _field, nil), do: nil
  defp typed(:timestamp, _field, %Timestamp{} = value), do: value

  # The lexer only produces timestamps for values with a DST marker, which
  # the standard requires on these fields.
  defp typed(:timestamp, field, _value) do
    error!("invalid timestamp for #{field}: missing DST marker")
  end

  defp typed(:string, field, _value), do: error!("invalid value for #{field}: expected text")

  defp typed({:measurement, _format}, field, _value) do
    error!("invalid value for #{field}: expected a number with a unit")
  end

  defp put_mbus_field(device, :last_reading, attrs, opts) do
    with [measured_at, value] <- attrs,
         %Timestamp{} = timestamp <- mbus_timestamp(measured_at, opts),
         %Measurement{} = measurement <- value(value, opts) do
      %{device | last_reading_measured_at: timestamp, last_reading_value: measurement}
    else
      _ -> error!("malformed M-Bus reading (#{OBIS.mbus_obis(device.channel, :last_reading)})")
    end
  end

  # Legacy (DSMR 2.x) gas readings spread the reading over several attributes:
  # (timestamp)(status)(interval)(count)(reference obis)(unit)(value)
  defp put_mbus_field(%MBusDevice{channel: channel} = device, :legacy_gas_reading, attrs, opts) do
    with [
           {:string, digits},
           _status,
           _interval,
           _count,
           {:obis, code},
           {:string, unit},
           {:string, raw}
         ] <-
           attrs,
         {:mbus, ^channel, :last_reading} <- OBIS.lookup(code),
         true <- raw =~ ~r/\A\d+\.\d+\z/ do
      %{
        device
        | last_reading_measured_at: timestamp(digits, nil),
          last_reading_value: %Measurement{
            unit: unit,
            value: number({:float, raw}, opts),
            raw: raw
          }
      }
    else
      _ ->
        error!("malformed legacy gas reading (#{OBIS.mbus_obis(channel, :legacy_gas_reading)})")
    end
  end

  defp put_mbus_field(device, field, attrs, opts) do
    Map.replace!(device, field, typed(:string, field, single_value(field, attrs, opts)))
  end

  # M-Bus readings converted from legacy meters (DSMR 2.2/3.0) carry a
  # timestamp without a DST marker.
  defp mbus_timestamp({:string, <<digits::binary-size(12)>>}, _opts), do: timestamp(digits, nil)
  defp mbus_timestamp(attr, opts), do: value(attr, opts)

  defp single_value(_field, [attr], opts), do: value(attr, opts)

  defp single_value(field, attrs, _opts) do
    error!("expected a single value for #{field}, got #{length(attrs)}")
  end

  defp unknown_value([attr], opts), do: value(attr, opts)
  defp unknown_value(attrs, opts), do: Enum.map(attrs, &value(&1, opts))

  defp value(nil, _opts), do: nil
  defp value({:string, value}, _opts), do: value
  defp value({:obis, code}, _opts), do: List.to_tuple(code)
  defp value({:timestamp, {digits, dst}}, _opts), do: timestamp(digits, dst)

  defp value({:measurement, {{_type, raw} = number, unit}}, opts) do
    %Measurement{unit: unit, value: number(number, opts), raw: raw}
  end

  defp timestamp(digits, dst) do
    case Timestamp.decode(digits, dst) do
      {:ok, timestamp} -> timestamp
      :error -> error!("invalid timestamp #{digits}#{dst}")
    end
  end

  defp number({:int, raw}, _opts), do: String.to_integer(raw)

  defp number({:float, raw}, %{floats: :native}) do
    String.to_float(raw)
  rescue
    ArgumentError -> error!("number out of range: #{raw}")
  end

  if Code.ensure_loaded?(Decimal) do
    defp number({:float, raw}, %{floats: :decimals}), do: Decimal.new(raw)
  else
    defp number({:float, _raw}, %{floats: :decimals}) do
      raise ArgumentError, "Decimal dependency is required when using floats: :decimals"
    end
  end
end
