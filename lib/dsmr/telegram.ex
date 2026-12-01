defmodule DSMR.Telegram do
  @moduledoc """
  A parsed DSMR telegram.

  A telegram contains the values broadcast by a smart meter at a point in time.
  Different DSMR versions expose different fields, so most fields are optional
  and remain `nil` when the input does not contain the corresponding OBIS code.

  Unknown OBIS codes are preserved in `unknown_fields` instead of being rejected.
  This keeps parsing tolerant of regional extensions and meter-specific fields.
  """

  alias DSMR.{Measurement, MBusDevice, OBIS, Timestamp}

  @obis_field_definitions OBIS.field_definitions()
  @power_failure_event List.to_tuple(OBIS.power_failure_event())

  @enforce_keys [:header, :checksum]
  defstruct [:header, :checksum] ++
              Keyword.keys(@obis_field_definitions) ++
              [mbus_devices: [], unknown_fields: []]

  @type obis_t() ::
          {non_neg_integer(), non_neg_integer(), non_neg_integer(), non_neg_integer(),
           non_neg_integer()}

  @type maybe(type) :: type | nil

  @type value_t() ::
          String.t()
          | integer()
          | float()
          | Decimal.t()
          | obis_t()
          | DSMR.Timestamp.t()
          | DSMR.Measurement.t()
          | nil

  @type unknown_field_t() :: {obis_t(), value_t() | [value_t()]}

  @type power_failure_event_t() :: [DSMR.Timestamp.t() | DSMR.Measurement.t()]

  obis_field_specs =
    Enum.map(@obis_field_definitions, fn {field, {_obis, type}} ->
      spec =
        case type do
          :string -> quote(do: maybe(String.t()))
          :timestamp -> quote(do: maybe(DSMR.Timestamp.t()))
          {:measurement, _format} -> quote(do: maybe(DSMR.Measurement.t()))
          :power_failures_log -> quote(do: maybe([power_failure_event_t()]))
        end

      {field, spec}
    end)

  @type t() :: %__MODULE__{
          unquote_splicing(obis_field_specs),
          header: String.t(),
          checksum: String.t(),
          mbus_devices: [DSMR.MBusDevice.t()],
          unknown_fields: [unknown_field_t()]
        }

  @doc """
  Decodes a hex-encoded octet-string value to its ASCII representation.

  The DSMR standard encodes octet-string values as hexadecimal ASCII: this
  applies to `equipment_id`, `text_message`, and `DSMR.MBusDevice`
  equipment ids. Parsed telegrams keep the raw hex value so that
  serialization stays lossless; use this function to read the decoded text.

  Returns `:error` when the value is not valid hex.

  ## Examples

      iex> DSMR.Telegram.decode_octet_string("4B384547303034303436333935353037")
      {:ok, "K8EG004046395507"}

      iex> DSMR.Telegram.decode_octet_string("XYZ")
      :error

  """
  @spec decode_octet_string(String.t()) :: {:ok, String.t()} | :error
  def decode_octet_string(value) when is_binary(value) do
    Base.decode16(value, case: :mixed)
  end

  @doc """
  Converts a Telegram struct back to its string representation.

  Fields with `nil` or empty string values are omitted.

  ## Examples

      iex> telegram = %DSMR.Telegram{
      ...>   header: "ISk5\\\\2MT382-1000",
      ...>   checksum: "5106",
      ...>   version: "50"
      ...> }
      iex> DSMR.Telegram.to_string(telegram)
      "/ISk5\\\\2MT382-1000\\r\\n\\r\\n1-3:0.2.8(50)\\r\\n!5106\\r\\n"

  """
  @spec to_string(t()) :: String.t()
  def to_string(%__MODULE__{} = telegram) do
    lines =
      [["/", telegram.header], ""] ++
        field_lines(telegram) ++
        Enum.flat_map(telegram.mbus_devices, &mbus_device_lines/1) ++
        Enum.map(telegram.unknown_fields, &unknown_field_line/1) ++
        [["!", telegram.checksum]]

    lines
    |> Enum.map(&[&1, "\r\n"])
    |> IO.iodata_to_binary()
  end

  defp field_lines(telegram) do
    for {field, {obis, type}} <- @obis_field_definitions,
        value = Map.fetch!(telegram, field),
        value != "" do
      [obis | field_attributes(type, value)]
    end
  end

  defp field_attributes(:power_failures_log, log) do
    Enum.map(
      [Integer.to_string(length(log)), @power_failure_event | List.flatten(log)],
      &attribute/1
    )
  end

  defp field_attributes({:measurement, format}, value), do: [attribute(value, format)]
  defp field_attributes(_type, value), do: [attribute(value)]

  defp mbus_device_lines(%MBusDevice{} = device) do
    reading =
      if device.last_reading_measured_at && device.last_reading_value do
        [
          attribute(device.last_reading_measured_at),
          # M-Bus gas readings use the F8(3,3) format: 5 integer digits, 3 decimals
          attribute(device.last_reading_value, {5, 3})
        ]
      end

    for {field, attributes} <- [
          device_type: optional_attribute(device.device_type),
          equipment_id: optional_attribute(device.equipment_id),
          last_reading: reading,
          valve_position: optional_attribute(device.valve_position)
        ],
        attributes do
      [OBIS.mbus_obis(device.channel, field) | attributes]
    end
  end

  defp optional_attribute(value) when value in [nil, ""], do: nil
  defp optional_attribute(value), do: [attribute(value)]

  defp unknown_field_line({code, values}) when is_list(values) do
    [format_obis(code) | Enum.map(values, &attribute/1)]
  end

  defp unknown_field_line({code, value}), do: [format_obis(code), attribute(value)]

  defp attribute(value, format \\ nil), do: ["(", format_value(value, format), ")"]

  defp format_value(nil, _format), do: ""
  defp format_value(value, _format) when is_binary(value), do: value
  defp format_value(value, _format) when is_number(value), do: Kernel.to_string(value)
  defp format_value(%Timestamp{} = timestamp, _format), do: Timestamp.encode(timestamp)
  defp format_value({_, _, _, _, _} = code, _format), do: format_obis(code)

  # Measurements parsed from a telegram carry the exact original text in
  # `raw`, which keeps serialization byte-for-byte lossless.
  defp format_value(%Measurement{raw: raw, unit: unit}, _format) when is_binary(raw) do
    [raw, "*", unit]
  end

  defp format_value(%Measurement{value: value, unit: unit}, format) do
    [format_number(value, format), "*", unit]
  end

  defp format_obis({a, b, c, d, e}), do: "#{a}-#{b}:#{c}.#{d}.#{e}"

  defp format_number(value, {int_digits, decimals}) when is_float(value) do
    :erlang.float_to_binary(value, decimals: decimals)
    |> pad_int_part(int_digits)
  end

  defp format_number(value, {int_digits, decimals}) when is_integer(value) do
    int = String.pad_leading(Integer.to_string(value), int_digits, "0")
    if decimals > 0, do: int <> "." <> String.duplicate("0", decimals), else: int
  end

  # Values without a spec-defined format (unknown OBIS codes, power failure
  # durations) get up to 3 decimals and an integer part padded to 6 digits.
  defp format_number(value, nil) when is_float(value) do
    :erlang.float_to_binary(value, decimals: 3)
    |> String.trim_trailing("0")
    |> String.trim_trailing(".")
    |> pad_int_part(6)
  end

  defp format_number(value, nil) when is_integer(value) do
    Integer.to_string(value)
    |> pad_int_part(6)
  end

  if Code.ensure_loaded?(Decimal) do
    defp format_number(%Decimal{} = value, {int_digits, decimals}) do
      Decimal.round(value, decimals)
      |> Decimal.to_string()
      |> pad_int_part(int_digits)
    end

    defp format_number(%Decimal{} = value, nil) do
      Decimal.to_string(value)
      |> pad_int_part(6)
    end
  end

  defp pad_int_part(str, int_digits) do
    case String.split(str, ".") do
      [int] -> String.pad_leading(int, int_digits, "0")
      [int, dec] -> String.pad_leading(int, int_digits, "0") <> "." <> dec
    end
  end
end
