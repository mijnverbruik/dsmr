telegram_v4_2 = File.read!(Path.expand("../test/fixtures/telegrams/v42_kaifa.txt", __DIR__))

Benchee.run(
  %{
    "DSMR.parse/1" => fn ->
      {:ok, _result} = DSMR.parse(telegram_v4_2, checksum: false)
    end,
    "DSMR.parse/1 with floats as decimals" => fn ->
      {:ok, _result} = DSMR.parse(telegram_v4_2, checksum: false, floats: :decimals)
    end,
    "DSMR.parse/1 with checksum validation" => fn ->
      {:ok, _result} = DSMR.parse(telegram_v4_2)
    end
  }
)
