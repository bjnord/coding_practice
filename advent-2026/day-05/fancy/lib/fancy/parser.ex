defmodule Fancy.Parser do
  @moduledoc """
  Parsing for `Fancy`.
  """

  alias Fancy.Microwave
  import NimbleParsec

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

  defparsec :op_app,
    ignore(string("["))
    |> integer(min: 1)
    |> ignore(string("]"))

  defparsec :op_mult,
    ignore(string("["))
    |> string("*")
    |> integer(min: 1)
    |> ignore(string("]"))

  defparsec :op_div,
    ignore(string("["))
    |> string("/")
    |> integer(min: 1)
    |> ignore(string("]"))

  defparsec :op_repl,
    ignore(string("["))
    |> integer(min: 1)
    |> string("->")
    |> integer(min: 1)
    |> ignore(string("]"))

  defparsec :op_oct,
    ignore(string("["))
    |> string("oct")
    |> ignore(string("]"))

  defparsec :op_bksp,
    ignore(string("["))
    |> string("bksp")
    |> ignore(string("]"))

  defparsec :inst_types,
    choice([
      parsec(:op_app),
      parsec(:op_mult),
      parsec(:op_div),
      parsec(:op_repl),
      parsec(:op_oct),
      parsec(:op_bksp),
    ])

  @spec parse_instruction(String.t()) :: Microwave.instruction()
  defp parse_instruction(inst) do
    {:ok, tokens, _, _, _, _} = inst_types(inst)
    decode(tokens)
  end

  defp decode(["oct"]), do: {:oct, nil, nil}
  defp decode(["bksp"]), do: {:bksp, nil, nil}
  defp decode([value]), do: {:app, value, nil}
  defp decode(["*", value]), do: {:mult, value, nil}
  defp decode(["/", value]), do: {:div, value, nil}
  defp decode([value, "->", value2]), do: {:repl, value, value2}
end
