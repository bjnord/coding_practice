defmodule Tree.Parser do
  @moduledoc """
  Parsing for `Tree`.
  """

  alias Tree.Present
  alias Tree.Region

  @doc ~S"""
  Parse an input file.

  See `parse_input_string/1` for details.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a tuple containing
  - a tuple of 6 presents
  - a list of regions
  """
  @spec parse_input_file(String.t()) :: {{Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()}, [Region.t()]}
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
  - a tuple of 6 presents
  - a list of regions
  """
  @spec parse_input_string(String.t()) :: {{Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()}, [Region.t()]}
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

  a tuple of 6 presents
  """
  @spec parse_presents([String.t()]) :: {Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()}
  def parse_presents(sections) do
    sections
    |> Enum.map(&Present.from_input_string/1)
    |> List.to_tuple()
  end

  @doc ~S"""
  Parse an input section containing a list of regions.

  ## Parameters

  - `section`: the puzzle input regions section

  ## Returns

  a list of regions
  """
  @spec parse_regions(String.t()) :: [Region.t()]
  def parse_regions(section) do
    section
    |> String.trim_trailing()
    |> String.split("\n", trim: true)
    |> Enum.map(&Region.from_input_string/1)
  end
end
