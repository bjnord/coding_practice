defmodule Warehouse.MixProject do
  use Mix.Project

  def project do
    [
      app: :warehouse,
      escript: escript_config(),
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:dialyxir, "~> 1.4", only: :dev, runtime: false},
      {:ex_doc, "~> 0.39", only: :dev, runtime: false},
      {:freedom_formatter, "~> 2.1.3", only: :dev},
      {:nimble_parsec, "~> 1.4.2"},
      #{:math, "~> 0.7.0"},
      #{:propcheck, "~> 1.5", only: [:test]},
      {:train, path: "../../train"},
    ]
  end

  defp escript_config do
    [
      main_module: Warehouse,
    ]
  end
end
