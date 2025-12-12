defmodule Tree.Parser do
  @moduledoc """
  Parsing for `Tree`.
  """

  @type present() :: integer()  # TODO
  @type region() :: {pos_integer(), pos_integer(), [integer()]}  # TODO will become Region.t()

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a tuple containing
  - a list of presents
  - a list of regions
  """
  @spec parse_input_file(String.t()) :: {[present()], [region()]}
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

  a tuple containing
  - a list of presents
  - a list of regions
  """
  @spec parse_input_string(String.t()) :: {[present()], [region()]}
  def parse_input_string(input) do
    {presents, regions} =
      input
      |> String.trim_trailing()
      |> String.split("\n\n", trim: true)
      |> Enum.split(6)
    {
      parse_presents(presents),
      parse_regions(List.first(regions)),
    }
  end

  @doc ~S"""
  Parse a list of input sections each containing a present.

  ## Parameters

  - `sections`: the puzzle input present sections

  ## Returns

  a list of presents
  """
  @spec parse_presents([String.t()]) :: [present()]
  def parse_presents(sections) do
    # TODO
    sections
    |> Enum.with_index()
    |> Enum.map(fn {_s, i} -> i end)
  end

  @doc ~S"""
  Parse an input section containing a list of regions.

  ## Parameters

  - `section`: the puzzle input regions section

  ## Returns

  a list of regions
  """
  @spec parse_regions(String.t()) :: [Tree.region()]
  def parse_regions(section) do
    section
    |> String.trim_trailing()
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_region/1)
  end

  defp parse_region(s) do
    [dim | counts] = String.split(s, " ")
    [x, y] = String.split(dim, ~r{\D}, trim: true)
    {
      String.to_integer(y),
      String.to_integer(x),
      Enum.map(counts, &String.to_integer/1),
    }
  end
end
