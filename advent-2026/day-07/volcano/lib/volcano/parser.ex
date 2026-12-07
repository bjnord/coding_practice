defmodule Volcano.Parser do
  @moduledoc """
  Parsing for `Volcano`.
  """

  import NimbleParsec

  # TODO change `any()` to something more qualified
  @type instruction :: {String.t(), atom(), any(), any()}

  @doc ~S"""
  Parse an input file.

  See `parse_input_line/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of instructions
  """
  @spec parse_input_file(String.t()) :: [instruction()]
  def parse_input_file(path) do
    path
    |> File.read!()
    |> parse_input_string()
  end

  @doc ~S"""
  Parse an input string.

  See `parse_input_line/1` for details.

  ## Parameters

  - `input`: the puzzle input

  ## Returns

  a list of instructions
  """
  @spec parse_input_string(String.t()) :: [instruction()]
  def parse_input_string(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_line/1)
  end

  defparsec :location_p,
    ascii_string([?A..?Z], min: 1)

  defparsec :inst_at,
    string("at ")
    |> integer(min: 1)
    |> ignore(string(","))
    |> integer(min: 1)

  defparsec :inst_offset,
    choice([ascii_char([?+]), ascii_char([?-])])
    |> integer(min: 1)
    |> ignore(string(","))
    |> choice([ascii_char([?+]), ascii_char([?-])])
    |> integer(min: 1)
    |> ignore(string(" from "))
    |> parsec(:location_p)

  defparsec :inst_between,
    string("between ")
    |> parsec(:location_p)
    |> ignore(string(" and "))
    |> parsec(:location_p)

  defparsec :instruction_p,
    parsec(:location_p)
    |> ignore(string(" is "))
    |> choice([
      parsec(:inst_at),
      parsec(:inst_offset),
      parsec(:inst_between),
    ])

  @doc ~S"""
  Parse an input line containing an instruction.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  an instruction tuple with:
  - the source location
  - the instruction type
  - the first operand
  - the second operand

  ## Examples
      iex> parse_line("A is at 10606,13707")
      {"A", :at, {13707, 10606}, nil}
      iex> parse_line("C is -91,+60 from D")
      {"C", :offset, {60, -91}, "D"}
      iex> parse_line("D is between E and B")
      {"D", :between, "E", "B"}
  """
  @spec parse_line(String.t()) :: instruction()
  def parse_line(line) do
    {:ok, tokens, _, _, _, _} = instruction_p(line)
    case Enum.at(tokens, 1) do
      "at " ->
        {Enum.at(tokens, 0), :at, {Enum.at(tokens, 3), Enum.at(tokens, 2)}, nil}
      "between " ->
        {Enum.at(tokens, 0), :between, Enum.at(tokens, 2), Enum.at(tokens, 3)}
      _ ->
        {Enum.at(tokens, 0), :offset, {signed_integer(tokens, 3), signed_integer(tokens, 1)}, Enum.at(tokens, 5)}
    end
  end

  defp signed_integer(tokens, i) do
    case Enum.at(tokens, i) do
      ?- -> -Enum.at(tokens, i + 1)
      ?+ -> Enum.at(tokens, i + 1)
    end
  end
end
