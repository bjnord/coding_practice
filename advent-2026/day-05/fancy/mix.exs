defmodule Fancy.MixProject do
  use Mix.Project

  def project do
    [
      app: :fancy,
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
      {:ex_doc, "~> 0.40.5", runtime: false},
      {:freedom_formatter, "~> 2.1.3", only: :dev},
      {:nimble_parsec, "~> 1.4.2"},
      #{:math, "~> 0.7.0"},
      #{:propcheck, "~> 1.5", only: [:test]},
      {:train, path: "../../train"},
      {:permutation, "~> 0.4.0"},
    ]
  end

  defp escript_config do
    [
      main_module: Fancy,
    ]
  end
end
