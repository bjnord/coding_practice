defmodule Warehouse.Parser do
  @moduledoc """
  Parsing for `Warehouse`.
  """

  import NimbleParsec

  @type operand :: integer() | :acc
  @type operator :: :+ | :-
  @type comparator :: :< | :> | nil
  @type comparand :: integer() | nil
  @type instruction :: {operand(), operator(), operand(), comparator(), comparand()}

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

  ###
  # h/t Google Gemini:
  defparsec :signed_int,
    optional(string("-"))
    |> integer(min: 1)
    |> post_traverse(:apply_sign)

  defp apply_sign(rest, [value, "-"], context, _line, _offset) do
    {rest, [-value], context}
  end
  defp apply_sign(rest, [value], context, _line, _offset) do
    {rest, [value], context}
  end
  # end Google Gemini code
  ###

  defparsec :operand,
    choice([
      parsec(:signed_int),
      string("acc"),
    ])

  defparsec :operator,
    choice([
      string(" + "),
      string(" - "),
    ])

  defparsec :comparator,
    choice([
      string(" < "),
      string(" > "),
    ])

  defparsec :conditional,
    ignore(string(" if acc"))
    |> parsec(:comparator)
    |> parsec(:signed_int)

  defparsec :equation,
    ignore(string("acc = "))
    |> parsec(:operand)
    |> parsec(:operator)
    |> parsec(:operand)
    |> optional(parsec(:conditional))

  @doc ~S"""
  Parse an input line containing an instruction.

  ## Parameters

  - `line`: the puzzle input line

  ## Returns

  a tuple with the two warehouse values

  ## Examples
      iex> parse_line("acc = acc + 513")
      {:acc, :+, 513, nil, nil}
      iex> parse_line("acc = acc + -48 if acc < 460")
      {:acc, :+, -48, :<, 460}
      iex> parse_line("acc = 4773 - acc if acc > -2385")
      {4773, :-, :acc, :>, -2385}
  """
  @spec parse_line(String.t()) :: instruction()
  def parse_line(line) do
    {:ok, tokens, _, _, _, _} = equation(line)
    decode(tokens)
  end

  defp decode(["acc", " + ", op_v, comp, comp_v]) do
    {:acc, :+, op_v, to_comparator(comp), comp_v}
  end
  defp decode(["acc", " + ", op_v]), do: {:acc, :+, op_v, nil, nil}
  defp decode([op_v, " - ", "acc", comp, comp_v]) do
    {op_v, :-, :acc, to_comparator(comp), comp_v}
  end
  defp decode([op_v, " - ", "acc"]), do: {op_v, :-, :acc, nil, nil}

  defp to_comparator(comp) do
    case comp do
      " < " -> :<
      " > " -> :>
    end
  end
end
