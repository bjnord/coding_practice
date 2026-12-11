defmodule Lake.Parser do
  @moduledoc """
  Parsing for `Lake`.
  """

  alias Train.Grid

  @type puzzle_square() :: {{integer(), integer()}, char()}

  @doc ~S"""
  Parse an input file.

  ## Parameters

  - `path`: the puzzle input file path

  ## Returns

  a list of regions, each being a list of `Grid`
  """
  @spec parse_input_file(String.t()) :: [[Grid.t()]]
  def parse_input_file(path) do
    path
    |> File.read!()
    |> parse_input_string()
  end

  @doc ~S"""
  Parse an input string.

  ## Parameters

  - `input`: the full puzzle input

  ## Returns

  a list of regions, each being a list of `Grid`
  """
  @spec parse_input_string(String.t()) :: [[Grid.t()]]
  def parse_input_string(input) do
    input
    |> String.trim_trailing()
    |> String.split("\n\n", trim: true)
    |> Enum.map(&(parse_region(&1)))
  end

  @doc ~S"""
  Parse an input region.

  A region is a grid that has multiple sub-grids, always 1 high by N wide,
  divided by solid top-to-bottom vertical walls. This function splits the
  region into the N grids.

  ## Parameters

  - `input`: the puzzle input for one region

  ## Returns

  a list of `Grid`
  """
  @spec parse_region(String.t()) :: [Grid.t()]
  def parse_region(input) do
    lines = String.split(input, "\n", trim: true)
    lines
    |> find_splits()
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(&(slice_region(lines, &1)))
    |> Enum.map(&(parse_to_grid(&1)))
  end

  defp parse_to_grid(lines) do
    lines
    |> Enum.with_index()
    |> Enum.flat_map(&parse_line/1)
    |> Grid.from_squares()
    |> mark_specials()
  end

  # This works because the starting position is always at the top-left
  # (position 1,1) of each sub-grid.
  defp find_splits(lines) do
    line2 = Enum.at(lines, 1)
    line2_len = String.length(line2)
    slice = Regex.run(~r/(#@[^@]+)#@/, line2) |> Enum.at(1)
    width = String.length(slice)
    Stream.cycle([true])
    |> Enum.reduce_while({1, [0]}, fn _, {n, acc} ->
      if n * width > line2_len do
        {:halt, Enum.reverse(acc)}
      else
        {:cont, {n + 1, [n * width | acc]}}
      end
    end)
  end

  defp slice_region(lines, [from, to]) do
    lines
    |> Enum.map(&(String.slice(&1, from..to)))
  end

  defp mark_specials(grid) do
    Grid.keys(grid)
    |> Enum.reduce(grid, fn pos, acc ->
      cond do
        Grid.get(acc, pos) == ?@ ->
          Grid.delete(acc, pos)
          |> Grid.set_meta(:start, pos)
        Grid.get(acc, pos) == ?S ->
          Grid.delete(acc, pos)
          |> Grid.set_meta(:shelter, pos)
        true ->
          acc
      end
    end)
  end

  @doc ~S"""
  Parse an input line containing puzzle square characters.

  ## Parameters

  - `line`: the puzzle input line
  - `y`: the y position of the input line

  ## Returns

  the non-empty puzzle square characters and their positions, as a list of
  `{{y, x}, ch}` tuples

  ## Examples
      iex> parse_line({".@..#", 0})
      [{{0, 1}, ?@}, {{0, 4}, ?#}]
      iex> parse_line({"..S#.", 1})
      [{{1, 2}, ?S}, {{1, 3}, ?#}]
  """
  @spec parse_line({String.t(), integer()}) :: [puzzle_square()]
  def parse_line({line, y}) do
    line
    |> String.to_charlist()
    |> Enum.with_index()
    |> Enum.reject(fn {ch, _x} -> ch == ?. end)
    |> Enum.map(fn {ch, x} -> {{y, x}, ch} end)
  end
end
