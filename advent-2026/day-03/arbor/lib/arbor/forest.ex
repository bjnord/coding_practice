defmodule Arbor.Forest do
  @moduledoc """
  Parsing for `Arbor`.
  """

  alias Train.Grid

  @type puzzle_square() :: {{integer(), integer()}, char()}

  @doc ~S"""
  Find the number of **grid-aligned** squares in a forest.

  This number is defined as "the number of times that four trees occur
  exactly at the four corners of a grid-aligned square".

  The current implementation runs in O(n^3) time, but it prunes away
  quite a few of the grid squares so in practice it's a lot quicker.

  ## Parameters

  - `grid`: the forest `Grid`

  ## Returns

  the number of squares found
  """
  @spec n_squares(Grid.t()) :: integer()
  def n_squares(grid) do
    # (`Grid` is sparsely populated; each key is guaranteed to have
    # a tree:)
    n_squares_for_trees(grid, Grid.keys(grid))
  end

  defp n_squares_for_trees(grid, trees) do
    for pos <- trees,
      delta <- 1..max_delta(grid, pos) do
        has_square_at?(grid, pos, delta)
      end
      |> Enum.count(&(&1))
  end

  # Find how big a square will fit, given the grid dimensions and current
  # position.
  defp max_delta(grid, {y, x}) do
    # (this would be inefficient for narrow rectangles, but all our puzzle
    # grids are square:)
    max_dim = max(grid.size.y, grid.size.x)
    max(max_dim - max(y, x) - 1, 1)
  end

  defp has_square_at?(grid, {y, x}, delta) do
    cond do
      Grid.get(grid, {y, x + delta}) != ?# ->
        false
      Grid.get(grid, {y + delta, x}) != ?# ->
        false
      Grid.get(grid, {y + delta, x + delta}) != ?# ->
        false
      true ->
        true
    end
  end

  @doc ~S"""
  Find the number of **rotated** squares in a forest.

  In addition to the squares found by `n_squares/1`, this function also
  "include[s] squares at any rotation".

  The current implementation runs in O(n^4) time, but by pruning away
  non-tree grid squares, and using simple concurrent processing, it's
  reasonably fast on a multi-core machine.

  ## Parameters

  - `grid`: the forest `Grid`

  ## Returns

  the number of squares found
  """
  @spec n_rot_squares(Grid.t()) :: integer()
  def n_rot_squares(grid) do
    # (`Grid` is sparsely populated; each key is guaranteed to have
    # a tree:)
    n_rot_squares_for_trees(grid, Grid.keys(grid))
  end

  defp n_rot_squares_for_trees(grid, trees) do
    trees
    |> Enum.map(fn pos ->
      Task.async(fn -> n_rot_squares_for_tree_at(grid, pos) end)
    end)
    |> Enum.map(&(Task.await(&1)))
    |> Enum.sum()
  end

  defp n_rot_squares_for_tree_at(grid, pos) do
    max_dim = max(grid.size.y, grid.size.x) - 1
    for delta <- 1..max_dim,
      offset <- rot_offsets(grid, pos, delta) do
        has_rot_square_at?(grid, pos, offset)
      end
      |> Enum.count(&(&1))
  end

  defp rot_offsets(grid, {y, x}, delta) do
    for dy <- 1..delta,
      dx = (delta - dy) do
        if Grid.in_bounds?(grid, {y + dy, x + dx}) do
          {dy, dx}
        else
          nil
        end
      end
      |> Enum.reject(&(&1 == nil))
  end

  defp has_rot_square_at?(grid, {y, x}, {dy, dx}) do
    cond do
      Grid.get(grid, {y + dy, x + dx}) != ?# ->
        false
      Grid.get(grid, {y + dy + dx, x + dx - dy}) != ?# ->
        false
      Grid.get(grid, {y + dx, x - dy}) != ?# ->
        false
      true ->
        true
    end
  end
end
