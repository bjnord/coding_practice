defmodule Push.Parser do
  @moduledoc """
  Parsing for `Push`.
  """

  alias Push.Machine

  @doc ~S"""
  Parse an input file.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a machine list
  """
  @spec parse_input_file(String.t()) :: [Machine.t()]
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

  a machine list
  """
  @spec parse_input_string(String.t()) :: [Machine.t()]
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
  end

  @doc ~S"""
  Parse an input line containing a machine specification.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  a machine
  """
  @spec parse_line(String.t()) :: Machine.t()
  def parse_line(line) do
    line
    |> Machine.from_spec()
  end
end
