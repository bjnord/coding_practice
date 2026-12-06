defmodule Airfield.Parser do
  @moduledoc """
  Parsing for `Airfield`.
  """

  import NimbleParsec

  @type node_id :: integer()
  @type graph :: %{node_id => MapSet.t()}

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  the lighting connection graph
  """
  @spec parse_input_file(String.t()) :: graph()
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

  the lighting connection graph

  ## Examples
      iex> parse_input_string("1-2,3\n2-3\n")
      %{1 => MapSet.new([2, 3]), 2 => MapSet.new([1, 3]), 3 => MapSet.new([1, 2])}
  """
  @spec parse_input_string(String.t()) :: graph()
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
    |> to_graph(%{})
  end

  defp to_graph([], graph), do: graph
  defp to_graph([{from, to_list} | rest], graph) do
    to_list
    |> Enum.reduce(graph, fn to, acc ->
      Map.update(acc, from, MapSet.new([to]), fn ms -> MapSet.put(ms, to) end)
      |> Map.update(to, MapSet.new([from]), fn ms -> MapSet.put(ms, from) end)
    end)
    |> then(&(to_graph(rest, &1)))
  end

  defparsec :node, integer(min: 1)
  defparsec :delimiter, ignore(string(","))
  defparsec :node_list,
    parsec(:node)
    |> repeat(parsec(:delimiter) |> concat(parsec(:node)))

  defparsec :connections,
    parsec(:node)
    |> ignore(string("-"))
    |> parsec(:node_list)

  @doc ~S"""
  Parse an input line containing light connections.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  a tuple:
  - the (single) "from" ID
  - a list of "to" ID(s)

  ## Examples
      iex> parse_line("1-2,3\n")
      {1, [2, 3]}
  """
  @spec parse_line(String.t()) :: {node_id(), [node_id()]}
  def parse_line(line) do
    {:ok, tokens, _, _, _, _} = connections(line)
    [from | to] = tokens
    {from, to}
  end
end
