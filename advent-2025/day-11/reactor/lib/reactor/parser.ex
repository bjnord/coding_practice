defmodule Reactor.Parser do
  @moduledoc """
  Parsing for `Reactor`.
  """

  @type device_graph :: %{String.t() => [String.t()]}

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a device graph
  """
  @spec parse_input_file(String.t()) :: device_graph()
  def parse_input_file(path) do
    path
    |> File.read!()
    |> parse_input_string()
  end

  @doc ~S"""
  Parse an input string.

  ## Parameters

  - `input`: the puzzle input

  ## Returns

  a device graph

  ## Examples
      iex> parse_input_string("jaz: tak fiv\nblu: sit doc bay\n")
      %{"jaz" => ["tak", "fiv"], "blu" => ["sit", "doc", "bay"]}
  """
  @spec parse_input_string(String.t()) :: device_graph()
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
    |> Enum.into(%{})
  end

  @doc ~S"""
  Parse an input line containing a device.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  a device tuple, with elements:
  - source node
  - destination node list

  ## Examples
      iex> parse_line("jaz: tak fiv\n")
      {"jaz", ["tak", "fiv"]}
  """
  @spec parse_line(String.t()) :: {String.t(), [String.t()]}
  def parse_line(line) do
    line
    |> String.trim_trailing()
    |> String.split(": ")
    |> then(fn [k, v] -> {k, String.split(v, " ")} end)
  end
end
