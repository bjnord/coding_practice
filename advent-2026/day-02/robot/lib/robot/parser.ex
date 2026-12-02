defmodule Robot.Parser do
  @moduledoc """
  Parsing for `Robot`.
  """

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of waypoints; each is a tuple with:
  - the color character (letter representing it)
  - the color index (0-5 in the "roygbv" set)
  """
  @spec parse_input_file(String.t()) :: [{integer(), integer()}]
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

  a list of waypoints; each is a tuple with:
  - the color character (letter representing it)
  - the color index (0-5 in the "roygbv" set)

  ## Example

      iex> parse_input_string("boy\n")
      [{?b, 4}, {?o, 1}, {?y, 2}]
  """
  @spec parse_input_string(String.t()) :: [{integer(), integer()}]
  def parse_input_string(input) do
    input
    |> String.trim()
    |> String.to_charlist()
    |> Enum.map(fn c -> {c, color_index(c)} end)
  end

  defp color_index(c) do
    Enum.find_index(~c"roygbv", &(&1 == c))
  end
end
