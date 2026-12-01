defmodule DSMR.OBIS do
  @moduledoc """
  OBIS code mappings used by the parser and serializer.

  OBIS codes identify the values contained in a DSMR telegram. This module maps
  known codes to `%DSMR.Telegram{}` and `%DSMR.MBusDevice{}` fields, in both
  directions.
  """

  # Single source of truth for telegram fields: field => {OBIS string, value type}.
  # The order is the serialization order.
  #
  # Measurement fields carry the spec-defined value format as
  # `{:measurement, {integer_digits, decimals}}` (e.g. F9(3,3) => `{6, 3}`),
  # used when serializing hand-built measurements that have no `raw` value.
  @telegram_field_definitions [
    version: {"1-3:0.2.8", :string},
    measured_at: {"0-0:1.0.0", :timestamp},
    equipment_id: {"0-0:96.1.1", :string},
    electricity_delivered_1: {"1-0:1.8.1", {:measurement, {6, 3}}},
    electricity_delivered_2: {"1-0:1.8.2", {:measurement, {6, 3}}},
    electricity_returned_1: {"1-0:2.8.1", {:measurement, {6, 3}}},
    electricity_returned_2: {"1-0:2.8.2", {:measurement, {6, 3}}},
    electricity_tariff_indicator: {"0-0:96.14.0", :string},
    electricity_currently_delivered: {"1-0:1.7.0", {:measurement, {2, 3}}},
    electricity_currently_returned: {"1-0:2.7.0", {:measurement, {2, 3}}},
    power_failures_count: {"0-0:96.7.21", :string},
    power_failures_long_count: {"0-0:96.7.9", :string},
    power_failures_log: {"1-0:99.97.0", :power_failures_log},
    voltage_sags_l1_count: {"1-0:32.32.0", :string},
    voltage_sags_l2_count: {"1-0:52.32.0", :string},
    voltage_sags_l3_count: {"1-0:72.32.0", :string},
    voltage_swells_l1_count: {"1-0:32.36.0", :string},
    voltage_swells_l2_count: {"1-0:52.36.0", :string},
    voltage_swells_l3_count: {"1-0:72.36.0", :string},
    actual_threshold_electricity: {"0-0:17.0.0", {:measurement, {3, 1}}},
    actual_switch_position: {"0-0:96.3.10", :string},
    text_message_code: {"0-0:96.13.1", :string},
    text_message: {"0-0:96.13.0", :string},
    # Voltage is padded to 4 integer digits, matching the example telegrams
    # in the DSMR 5.0.2 P1 companion standard ("0230.0*V").
    voltage_l1: {"1-0:32.7.0", {:measurement, {4, 1}}},
    voltage_l2: {"1-0:52.7.0", {:measurement, {4, 1}}},
    voltage_l3: {"1-0:72.7.0", {:measurement, {4, 1}}},
    phase_power_current_l1: {"1-0:31.7.0", {:measurement, {3, 0}}},
    phase_power_current_l2: {"1-0:51.7.0", {:measurement, {3, 0}}},
    phase_power_current_l3: {"1-0:71.7.0", {:measurement, {3, 0}}},
    currently_delivered_l1: {"1-0:21.7.0", {:measurement, {2, 3}}},
    currently_delivered_l2: {"1-0:41.7.0", {:measurement, {2, 3}}},
    currently_delivered_l3: {"1-0:61.7.0", {:measurement, {2, 3}}},
    currently_returned_l1: {"1-0:22.7.0", {:measurement, {2, 3}}},
    currently_returned_l2: {"1-0:42.7.0", {:measurement, {2, 3}}},
    currently_returned_l3: {"1-0:62.7.0", {:measurement, {2, 3}}}
  ]

  # M-Bus device fields repeat per channel; the channel takes the place of
  # the "*". `legacy_gas_reading` is the DSMR 2.x form of `last_reading`.
  @mbus_field_mappings [
    device_type: "0-*:24.1.0",
    equipment_id: "0-*:96.1.0",
    last_reading: "0-*:24.2.1",
    valve_position: "0-*:24.4.0",
    legacy_gas_reading: "0-*:24.3.0"
  ]

  to_list = fn obis ->
    obis |> String.split(["-", ":", "."]) |> Enum.map(&String.to_integer/1)
  end

  @telegram_fields_by_obis Map.new(@telegram_field_definitions, fn {field, {obis, type}} ->
                             {to_list.(obis), {field, type}}
                           end)

  @mbus_fields_by_obis Map.new(@mbus_field_mappings, fn {field, "0-*:" <> rest} ->
                         {to_list.(rest), field}
                       end)

  @telegram_field_mappings Enum.map(@telegram_field_definitions, fn {field, {obis, _type}} ->
                             {field, obis}
                           end)

  @doc false
  @spec lookup([non_neg_integer()]) ::
          {:telegram, atom(), value_type()} | {:mbus, non_neg_integer(), atom()} | nil
  def lookup([0, channel | rest]) when is_map_key(@mbus_fields_by_obis, rest) do
    {:mbus, channel, Map.fetch!(@mbus_fields_by_obis, rest)}
  end

  def lookup(obis_list) do
    with {field, type} <- Map.get(@telegram_fields_by_obis, obis_list) do
      {:telegram, field, type}
    end
  end

  @doc false
  @spec mbus_obis(non_neg_integer(), atom()) :: String.t()
  def mbus_obis(channel, field) do
    @mbus_field_mappings
    |> Keyword.fetch!(field)
    |> String.replace("*", Integer.to_string(channel))
  end

  # The code announcing the events inside a power failures log:
  # `1-0:99.97.0(count)(0-0:96.7.19)(timestamp)(duration)...`
  @doc false
  @spec power_failure_event() :: [non_neg_integer()]
  def power_failure_event, do: [0, 0, 96, 7, 19]

  @doc """
  Returns the OBIS code string for a given telegram field.

  ## Examples

      iex> DSMR.OBIS.get_obis(:version)
      "1-3:0.2.8"

      iex> DSMR.OBIS.get_obis(:electricity_delivered_1)
      "1-0:1.8.1"
  """
  @spec get_obis(atom()) :: String.t() | nil
  for {field, obis_str} <- @telegram_field_mappings do
    def get_obis(unquote(field)), do: unquote(obis_str)
  end

  def get_obis(_field), do: nil

  @doc """
  Returns the telegram fields in serialization order.

  ## Examples

      iex> fields = DSMR.OBIS.field_order()
      iex> hd(fields)
      :version
      iex> :electricity_delivered_1 in fields
      true
  """
  @spec field_order() :: [atom()]
  def field_order do
    Keyword.keys(@telegram_field_mappings)
  end

  @doc """
  Returns the field name for a given OBIS code list.

  ## Examples

      iex> DSMR.OBIS.get_field([1, 3, 0, 2, 8])
      :version

      iex> DSMR.OBIS.get_field([1, 0, 1, 8, 1])
      :electricity_delivered_1

      iex> DSMR.OBIS.get_field([99, 99, 99, 99, 99])
      nil
  """
  @spec get_field(list(non_neg_integer())) :: atom() | nil
  def get_field(obis_list) when is_list(obis_list) do
    case Map.get(@telegram_fields_by_obis, obis_list) do
      {field, _type} -> field
      nil -> nil
    end
  end

  @doc """
  Returns the ordered field definitions: `{field, {obis_string, value_type}}`.

  This is the single source of truth for telegram fields; `DSMR.Telegram`
  derives its struct and typespec from it at compile time.
  """
  @spec field_definitions() :: [{atom(), {String.t(), value_type()}}]
  def field_definitions, do: @telegram_field_definitions

  @type value_type() :: :string | :timestamp | {:measurement, format()} | :power_failures_log

  @typedoc """
  Spec-defined measurement value format as `{integer_digits, decimals}`.

  For example the DSMR `F9(3,3)` energy register format is `{6, 3}`:
  six integer digits and three decimals.
  """
  @type format() :: {non_neg_integer(), non_neg_integer()}

  @measurement_formats for {field, {_obis, {:measurement, format}}} <-
                             @telegram_field_definitions,
                           into: %{},
                           do: {field, format}

  @doc """
  Returns the spec-defined measurement format for a field, or `nil` when the
  field is not a measurement.

  ## Examples

      iex> DSMR.OBIS.get_format(:voltage_l1)
      {4, 1}

      iex> DSMR.OBIS.get_format(:version)
      nil
  """
  @spec get_format(atom()) :: format() | nil
  def get_format(field), do: Map.get(@measurement_formats, field)

  @doc """
  Returns all field-to-OBIS mappings as a map.
  """
  @spec all_mappings() :: %{atom() => String.t()}
  def all_mappings, do: Map.new(@telegram_field_mappings)
end
