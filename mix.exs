defmodule DSMR.MixProject do
  use Mix.Project

  @source_url "https://github.com/mijnverbruik/dsmr"
  @version "2.0.0"

  def project do
    [
      app: :dsmr,
      version: @version,
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      compilers: [:leex, :yecc] ++ Mix.compilers(),
      package: package(),
      description: "A library for parsing Dutch Smart Meter Requirements (DSMR) telegram data",
      name: "DSMR",
      docs: docs()
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:benchee, "~> 1.3", only: :dev},
      {:decimal, "~> 3.1", optional: true},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.30", only: :dev, runtime: false},
      {:stream_data, "~> 1.1", only: [:dev, :test]}
    ]
  end

  defp docs do
    [
      main: "DSMR",
      source_ref: "v#{@version}",
      source_url: @source_url,
      extras: Path.wildcard("examples/*.livemd"),
      groups_for_extras: [Examples: ~r"^examples/"]
    ]
  end

  defp package() do
    [
      licenses: ["Apache-2.0"],
      maintainers: ["Robin van der Vleuten"],
      files: ["lib", "mix.exs", "README*", "CHANGELOG*", "LICENSE", "src"],
      links: %{"GitHub" => @source_url}
    ]
  end
end
