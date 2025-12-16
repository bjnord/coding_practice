defmodule Tree.Region do
  @moduledoc """
  Region functions.
  """

  alias Decor.Grid
  alias Tree.Present

  defstruct grid: %Grid{},
    presents: {%Present{}, %Present{}, %Present{}, %Present{}, %Present{}, %Present{}},
    remaining_n_presents: {0, 0, 0, 0, 0, 0},
    n_presents_placed: 0,
    next_char: ?A,
    possible_placements: %{}

  @type t :: %__MODULE__{
    grid: Grid.t(),
    presents: {Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()},
    remaining_n_presents: {integer(), integer(), integer(), integer(), integer(), integer()},
    n_presents_placed: non_neg_integer(),
    next_char: integer(),
    possible_placements: %{Grid.position() => boolean()},
  }

  @doc """
  Construct a region from a puzzle input string.
  """
  @spec from_input_string(String.t(), {Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()}) :: __MODULE__.t()
  def from_input_string(input, presents) do
    [dim_input | counts_input] = String.split(input, " ")
    {dim_y, dim_x} = grid_dim_from_input(dim_input)
    grid = Grid.create(dim_y, dim_x)
    remaining_n_presents = present_counts_from_input(counts_input)
    %__MODULE__{
      grid: grid,
      presents: presents,
      remaining_n_presents: remaining_n_presents,
      n_presents_placed: 0,
      possible_placements: possible_placements(grid),
    }
  end

  defp grid_dim_from_input(dim_input) do
    [x, y] = String.split(dim_input, ~r{\D}, trim: true)
    {String.to_integer(y), String.to_integer(x)}
  end

  defp present_counts_from_input(counts_input) do
    counts_input
    |> Enum.map(&String.to_integer/1)
    |> List.to_tuple()
  end

  @doc """
  Produce list of possible present placements for a region grid.
  """
  @spec possible_placements(Grid.t()) :: %{Grid.position() => boolean()}
  def possible_placements(grid) do
    for y <- 0..(grid.size.y - 3),
      x <- 0..(grid.size.x - 3),
      do: {{y, x}, true},
      into: %{}
  end

  @doc """
  Have all presents been placed?

  (_i.e._ they all fit)
  """
  @spec solved?(__MODULE__.t()) :: boolean()
  def solved?(region) when region.remaining_n_presents == {0, 0, 0, 0, 0, 0}, do: true
  def solved?(_region), do: false

  @doc """
  Is it impossible to fit all presents in the tree region?
  """
  @spec unsolvable?(__MODULE__.t()) :: boolean()
  def unsolvable?(region) when map_size(region.possible_placements) == 0, do: true
  def unsolvable?(_region), do: false

  @doc """
  Would a present in this placement touch another present?

  (always counts as true for edge placements)
  """
  def placement_touches_present?(region, placement) do
    placement_touches_x?(region, placement) && placement_touches_y?(region, placement)
  end

  defp placement_touches_x?(region, {y, x}) do
    if x == 0 do
      true
    else
      0..2
      |> Enum.any?(fn dy -> Grid.get(region.grid, {y + dy, x - 1}) end)
    end
  end

  defp placement_touches_y?(region, {y, x}) do
    if y == 0 do
      true
    else
      0..2
      |> Enum.any?(fn dx -> Grid.get(region.grid, {y - 1, x + dx}) end)
    end
  end

  @doc """
  Does a present in this placement fit?
  """
  def present_fits?(region, {y, x}, tile_map) do
    Map.keys(tile_map)
    |> Enum.all?(fn {ty, tx} ->
      Grid.get(region.grid, {y + ty, x + tx}) == nil
    end)
    #|> IO.inspect(label: "present_fits? #{inspect(tile_map)}")
  end

  @doc """
  Add present to tree region at the indicated placement.
  """
  def add_present(region, {y, x}, i, tile_map) do
    Map.keys(tile_map)
    |> Enum.reduce(region, fn {ty, tx}, acc ->
      new_grid = Grid.put(acc.grid, {y + ty, x + tx}, region.next_char)
      %{acc | grid: new_grid}
    end)
    |> then(&(update_present_counts(&1, i)))
    |> then(&(update_possible_placements(&1, {y, x})))
  end

  defp update_present_counts(region, i) do
    n_presents_placed = region.n_presents_placed + 1
    next_char = region.next_char + 1
    n_presents_i = elem(region.remaining_n_presents, i) - 1
    remaining_n_presents = put_elem(region.remaining_n_presents, i, n_presents_i)
    %{region | n_presents_placed: n_presents_placed, next_char: next_char, remaining_n_presents: remaining_n_presents}
  end

  defp update_possible_placements(region, pos) do
    possible_placements =
      region.possible_placements
      |> Map.keys()
      |> Enum.filter(&(viable_placement?(region, pos, &1)))
      |> Enum.map(&({&1, true}))
      |> Enum.into(%{})
    %{region | possible_placements: possible_placements}
  end

  # given a new present at `{y, x}`: is a placement at `{py, px}`
  # still viable?
  defp viable_placement?(region, {y, x}, {py, px}) do
    cond do
      # just placed a present here:
      {y, x} == {py, px} -> false
      # too far away to be affected by that present's placement:
      (py - y) >= 3      -> true
      (px - x) >= 3      -> true
      # otherwise check the region grid squares:
      true               -> might_fit?(region, {py, px})
    end
  end

  # (these are the only checks we can do without knowing the orientation)
  # (1) check the left and top edges of the potential placement position;
  #     if either is completely full, no present orientation would fit
  # (2) every piece has at least 2 corners;
  #     if 3-4 corners are occupied, no present orientation would fit
  defp might_fit?(region, pos) do
    might_fit_left?(region, pos) && might_fit_top?(region, pos) &&
      might_fit_corners?(region, pos)
  end

  defp might_fit_left?(region, {py, px}) do
    py..py+2
    |> Enum.any?(fn y -> Map.get(region.grid, {y, px}) == nil end)
  end

  defp might_fit_top?(region, {py, px}) do
    px..px+2
    |> Enum.any?(fn x -> Map.get(region.grid, {py, x}) == nil end)
  end

  defp might_fit_corners?(region, {py, px}) do
    [{0, 0}, {0, 2}, {2, 0}, {2, 2}]
    |> Enum.count(fn {y, x} -> Map.get(region.grid, {py + y, px + x}) == nil end)
    |> then(&(&1 > 1))
  end

  defp debug(), do: !!System.get_env("DEBUG")

  def dump(region) do
    if debug() do
      remaining_s =
        region.remaining_n_presents
        |> Tuple.to_list()
        |> Enum.map(&Integer.to_string/1)
        |> Enum.join(" ")
      possible_s =
        region.possible_placements
        |> Enum.count()
      IO.puts("== Region state =======================================")
      IO.puts("placed #{region.n_presents_placed} | remaining #{remaining_s} | possible #{possible_s}")
      IO.puts("-------------------------------------------------------")
      IO.puts(Grid.to_string(region.grid))
    end
  end
end
