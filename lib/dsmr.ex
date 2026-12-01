defmodule DSMR do
  @moduledoc "README.md"
             |> File.read!()
             |> String.split("<!-- MDOC !-->")
             |> Enum.fetch!(1)

  @type parse_opt() ::
          {:checksum, boolean()} | {:floats, :native | :decimals} | {:lenient, boolean()}

  defmodule ChecksumError do
    @moduledoc """
    Raised or returned when a telegram checksum does not match.

    Contains the checksum found in the telegram (`expected`) and the checksum
    computed from the telegram contents (`actual`).
    """

    @type t() :: %__MODULE__{expected: binary(), actual: binary()}

    defexception [:expected, :actual]

    @impl true
    def message(%__MODULE__{expected: expected, actual: actual}) do
      "checksum mismatch: telegram says #{inspect(expected)}, computed #{inspect(actual)}"
    end
  end

  defmodule ParseError do
    @moduledoc """
    Raised or returned when a telegram cannot be parsed.
    """

    @type t() :: %__MODULE__{message: binary()}

    defexception [:message]
  end

  alias DSMR.{Parser, Telegram}

  @doc """
  Parses a telegram and returns a `DSMR.Telegram` struct.

  This is the raising variant of `parse/2`.
  """
  @spec parse!(binary(), [parse_opt()]) :: Telegram.t() | no_return()
  def parse!(string, options \\ []) do
    case parse(string, options) do
      {:ok, telegram} -> telegram
      {:error, error} -> raise error
    end
  end

  @doc """
  Parses a telegram.

  Returns `{:ok, telegram}` on success. Invalid input returns
  `{:error, %DSMR.ParseError{}}`; checksum mismatches return
  `{:error, %DSMR.ChecksumError{}}`.

  ## Options

    * `:checksum` - validates the CRC16 checksum when `true`. Defaults to `true`.

    * `:floats` - controls how decimal numbers are parsed:

      * `:native` - returns native floats. This is the default.
      * `:decimals` - returns `%Decimal{}` structs for decimal values.

    * `:lenient` - tolerates common deviations from the DSMR standard seen in
      real-world setups when `true`. Defaults to `false`.

      * LF-only line endings (e.g. from serial readers that strip carriage
        returns) are converted back to CRLF before parsing and checksum
        validation.
      * Power failure logs whose declared event count does not match the
        number of events (seen on some meters) are accepted; the events
        actually present are used.
  """
  @spec parse(binary(), [parse_opt()]) ::
          {:ok, Telegram.t()} | {:error, ParseError.t() | ChecksumError.t()}
  def parse(string, options \\ []) when is_binary(string) and is_list(options) do
    lenient = Keyword.get(options, :lenient, false)
    string = if lenient, do: restore_crlf(string), else: string
    parser_opts = %{floats: Keyword.get(options, :floats, :native), lenient: lenient}

    with {:ok, telegram} <- Parser.parse(string, parser_opts),
         :ok <- validate_checksum(string, telegram, Keyword.get(options, :checksum, true)) do
      {:ok, telegram}
    end
  end

  # Meters compute the CRC over CRLF line endings, so checksum validation
  # needs them back when a serial reader stripped the carriage returns.
  defp restore_crlf(string) do
    string
    |> String.replace("\r\n", "\n")
    |> String.replace("\n", "\r\n")
  end

  defp validate_checksum(_string, _telegram, false), do: :ok

  # An empty checksum is only valid for telegrams that predate DSMR 4.0
  # (recognizable by the absence of the version line, 1-3:0.2.8).
  defp validate_checksum(_string, %Telegram{checksum: "", version: nil}, true), do: :ok

  defp validate_checksum(string, %Telegram{checksum: expected}, true) do
    # The grammar guarantees the telegram ends with "!" <> checksum <> "\r\n";
    # the CRC16 covers everything up to and including the "!".
    crc_length = byte_size(string) - byte_size(expected) - 2
    actual = DSMR.CRC16.checksum(binary_part(string, 0, crc_length))

    if actual === String.upcase(expected) do
      :ok
    else
      {:error, %ChecksumError{expected: expected, actual: actual}}
    end
  end
end
