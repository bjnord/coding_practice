defmodule Facility.Parser do
  @moduledoc """
  Parsing for `Facility`.
  """

  @type parameters :: {[char()], integer(), integer()}

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a tuple with the facility parameters:
  - the seed
  - the password start
  - the password length
  """
  @spec parse_input_file(String.t()) :: parameters()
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

  a tuple with the facility parameters:
  - the seed
  - the password start
  - the password length
  """
  @spec parse_input_string(String.t()) :: parameters()
  def parse_input_string(input) do
    input
    |> String.split()
    |> extract_from_tokens()
  end

  defp extract_from_tokens([_, seed, _, _, start, _, _, len]) do
    {
      String.to_charlist(seed),
      String.to_integer(start),
      String.to_integer(len),
    }
  end
end
