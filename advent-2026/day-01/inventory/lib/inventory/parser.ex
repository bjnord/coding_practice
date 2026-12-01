defmodule Inventory.Parser do
  @moduledoc """
  Parsing for `Inventory`.
  """

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of container ID numbers
  """
  @spec parse_input_file(String.t()) :: [String.t()]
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

  a list of container ID numbers

  ## Examples
      iex> parse_input_string("111\n456\n999\n")
      ["111", "456", "999"]
  """
  @spec parse_input_string(String.t()) :: [String.t()]
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
  end
end
