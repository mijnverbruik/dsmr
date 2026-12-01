defmodule DSMR.TelegramFixtures do
  @moduledoc """
  Telegram fixtures for testing both happy paths and error cases.
  """

  @doc """
  Returns a basic telegram with valid structure.
  """
  def basic_telegram(checksum \\ "2A99") do
    Enum.join([
      "/TEST\r\n",
      "\r\n",
      "1-3:0.2.8(50)\r\n",
      "!#{checksum}\r\n"
    ])
  end

  @doc """
  Returns a telegram with maximum M-Bus devices (4 channels).
  """
  def max_mbus_telegram do
    Enum.join([
      "/TEST\r\n",
      "\r\n",
      "0-1:24.1.0(003)\r\n",
      "0-1:96.1.0(1111111111111111)\r\n",
      "0-1:24.2.1(230101120000W)(00111.111*m3)\r\n",
      "0-2:24.1.0(003)\r\n",
      "0-2:96.1.0(2222222222222222)\r\n",
      "0-2:24.2.1(230101120000W)(00222.222*m3)\r\n",
      "0-3:24.1.0(007)\r\n",
      "0-3:96.1.0(3333333333333333)\r\n",
      "0-3:24.2.1(230101120000W)(00333.333*m3)\r\n",
      "0-4:24.1.0(003)\r\n",
      "0-4:96.1.0(4444444444444444)\r\n",
      "0-4:24.2.1(230101120000W)(00444.444*m3)\r\n",
      "!366F\r\n"
    ])
  end

  @doc """
  Returns a telegram with invalid timestamp (month 13).
  """
  def invalid_timestamp_telegram(type \\ :invalid_month) do
    timestamp =
      case type do
        :invalid_month -> "991399235959W"
        :invalid_day -> "991132235959W"
        :invalid_hour -> "991130245959W"
        :invalid_minute -> "991130236059W"
        :invalid_second -> "991130235960W"
        :feb_30 -> "990230120000W"
        :too_short -> "99113023W"
        :too_long -> "99113023595999W"
        :missing_dst -> "991130235959"
        :lowercase_dst -> "991130235959s"
      end

    Enum.join([
      "/TEST\r\n",
      "\r\n",
      "0-0:1.0.0(#{timestamp})\r\n",
      "!XXXX\r\n"
    ])
  end

  @doc """
  Returns a telegram with invalid measurement value.
  """
  def invalid_measurement_telegram(type \\ :multiple_decimals) do
    value =
      case type do
        :multiple_decimals -> "123.45.67*kWh"
        :no_asterisk -> "123.45kWh"
        :empty_value -> "*kWh"
      end

    Enum.join([
      "/TEST\r\n",
      "\r\n",
      "1-0:1.8.1(#{value})\r\n",
      "!AA23\r\n"
    ])
  end

  @doc """
  Returns a truncated telegram.
  """
  def truncated_telegram(type \\ :mid_line) do
    case type do
      :mid_line -> "/TEST\r\n\r\n1-3:0.2.8(5"
      :mid_obis -> "/TEST\r\n\r\n1-3:0"
      :mid_measurement -> "/TEST\r\n\r\n1-0:1.8.1(001581.12"
      :no_delimiter -> "/TEST\r\n\r\n1-3:0.2.8(50)\r\n"
      :no_final_crlf -> "/TEST\r\n\r\n1-3:0.2.8(50)\r\n!5106"
    end
  end

  @doc """
  Returns a telegram with malformed structure.
  """
  def malformed_structure_telegram(type \\ :no_opening_paren) do
    case type do
      :no_opening_paren -> "/TEST\r\n\r\n1-0:1.8.1123.45*kWh)\r\n!AA23\r\n"
      :no_closing_paren -> "/TEST\r\n\r\n1-0:1.8.1(123.45*kWh\r\n!AA23\r\n"
      :empty_attrs -> "/TEST\r\n\r\n1-0:1.8.1()\r\n!AA23\r\n"
    end
  end

  @doc """
  Returns a telegram with checksum format variations.
  """
  def checksum_format_telegram(type) do
    checksum =
      case type do
        :empty -> ""
      end

    Enum.join([
      "/TEST\r\n",
      "\r\n",
      "1-3:0.2.8(50)\r\n",
      "!#{checksum}\r\n"
    ])
  end

  @doc """
  Returns a telegram with line ending variations.
  """
  def line_ending_telegram(type \\ :lf_only) do
    case type do
      :lf_only -> "/TEST\n\n1-3:0.2.8(50)\n!2A99\n"
      :mixed -> "/TEST\r\n\n1-3:0.2.8(50)\n!2A99\r\n"
      :extra_blanks -> "/TEST\r\n\r\n\r\n1-3:0.2.8(50)\r\n\r\n!2A99\r\n"
    end
  end

  @doc """
  Returns a telegram with header variations.
  """
  def header_variation_telegram(header) do
    Enum.join([
      "/#{header}\r\n",
      "\r\n",
      "1-3:0.2.8(50)\r\n",
      "!AA23\r\n"
    ])
  end

  @fixtures_dir Path.expand("../fixtures/telegrams", __DIR__)

  @doc """
  Returns the raw contents of `test/fixtures/telegrams/<name>.txt`.

  Fixture files hold complete telegrams exactly as a meter sends them,
  including CRLF line endings and a valid CRC16 checksum (pre-v4 telegrams
  have no checksum).
  """
  def fixture!(name), do: File.read!(Path.join(@fixtures_dir, name <> ".txt"))

  @doc """
  Returns the paths of all telegram fixture files.
  """
  def fixture_paths, do: Path.wildcard(Path.join(@fixtures_dir, "*.txt"))
end
