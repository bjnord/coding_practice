defmodule Fancy.Parser do
  @moduledoc """
  Parsing for `Fancy`.
  """

  alias Fancy.Microwave

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of instructions
  """
  @spec parse_input_file(String.t()) :: [Microwave.instruction()]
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

  a list of instructions

  ## Examples

      iex> parse_input_string("[*5] [/3] [2->1]\n")
      [{:mult, 5, nil}, {:div, 3, nil}, {:repl, 2, 1}]
      iex> parse_input_string("[oct] [4] [bksp]\n")
      [{:oct, nil, nil}, {:app, 4, nil}, {:bksp, nil, nil}]
  """
  @spec parse_input_string(String.t()) :: [Microwave.instruction()]
  def parse_input_string(input) do
    input
    |> String.trim()
    |> String.split(" ")
    |> Enum.map(&parse_instruction/1)
  end

  # FIXME this would be cleaner using NimbleParsec
  @spec parse_instruction(String.t()) :: Microwave.instruction()
  defp parse_instruction("[oct]"), do: {:oct, nil, nil}
  defp parse_instruction("[bksp]"), do: {:bksp, nil, nil}
  defp parse_instruction(s) do
    cond do
      String.slice(s, 0, 2) == "[*" ->
        op = String.to_integer(String.slice(s, 2, 1))
        {:mult, op, nil}
      String.slice(s, 0, 2) == "[/" ->
        op = String.to_integer(String.slice(s, 2, 1))
        {:div, op, nil}
      String.slice(s, 2, 2) == "->" ->
        op1 = String.to_integer(String.slice(s, 1, 1))
        op2 = String.to_integer(String.slice(s, 4, 1))
        {:repl, op1, op2}
      true ->
        op = String.to_integer(String.slice(s, 1, 1))
        {:app, op, nil}
    end
  end
end
