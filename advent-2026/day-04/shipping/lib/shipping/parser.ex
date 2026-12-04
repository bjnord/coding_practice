defmodule Shipping.Parser do
  @moduledoc """
  Parsing for `Shipping`.
  """

  @type barcode_descriptor :: {integer(), integer(), map()}

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of barcode descriptors: a tuple containing:
  - barcode length
  - number of colors used
  - `Map` of known colors: key = position index, value = color
  """
  @spec parse_input_file(String.t()) :: [barcode_descriptor()]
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

  a list of barcode descriptors: a tuple containing:
  - barcode length
  - number of colors used
  - `Map` of known colors: key = position index, value = color
  """
  @spec parse_input_string(String.t()) :: [barcode_descriptor()]
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
  end

  @doc ~S"""
  Parse an input line containing a barcode.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  a barcode descriptor: a tuple containing:
  - barcode length
  - number of colors used
  - `Map` of known colors: key = position index, value = color

  ## Examples
      iex> parse_line("r?g?b?")
      {6, 3, %{0 => ?r, 2 => ?g, 4 => ?b}}
      iex> parse_line("???")
      {3, 0, %{}}
  """
  @spec parse_line(String.t()) :: barcode_descriptor()
  def parse_line(line) do
    barcode =
      line
      |> String.to_charlist()
      |> Enum.with_index(&({&2, &1}))
      |> Enum.reject(fn {_, v} -> v == ?? end)
      |> Map.new()
    {
      String.length(line),
      length(Enum.uniq(Map.values(barcode))),
      barcode
    }
  end
end
