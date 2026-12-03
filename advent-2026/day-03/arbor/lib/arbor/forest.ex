defmodule Arbor.Forest do
  @moduledoc """
  Parsing for `Arbor`.
  """

  alias Train.Grid

  @type puzzle_square() :: {{integer(), integer()}, char()}

  @doc ~S"""
  Find the number of squares in a forest.

  This number is defined as "the number of times that four trees occur
  exactly at the four corners of a grid-aligned square".

  ## Parameters

  - `grid`: the forest `Grid`

  ## Returns

  the number of squares found
  """
  @spec n_squares(Grid.t()) :: integer()
  def n_squares(grid) do
    grid.size.x  # FIXME
  end
end
