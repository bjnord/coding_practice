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
    possible_placements: %{}

  @type t :: %__MODULE__{
    grid: Grid.t(),
    presents: {Present.t(), Present.t(), Present.t(), Present.t(), Present.t(), Present.t()},
    remaining_n_presents: {integer(), integer(), integer(), integer(), integer(), integer()},
    n_presents_placed: non_neg_integer(),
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
end
