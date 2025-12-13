defmodule Tree.Region do
  @moduledoc """
  Region functions.
  """

  alias Decor.Grid

  defstruct grid: %Grid{},
    remaining_n_presents: {0, 0, 0, 0, 0, 0},
    n_presents_placed: 0,
    possible_placements: []

  @type t :: %__MODULE__{
    grid: Grid.t(),
    remaining_n_presents: {integer(), integer(), integer(), integer(), integer(), integer()},
    n_presents_placed: non_neg_integer(),
    possible_placements: [Grid.position()],
  }

  @doc """
  Construct a region from a puzzle input string.
  """
  @spec from_input_string(String.t()) :: __MODULE__.t()
  def from_input_string(input) do
    [dim_input | counts_input] = String.split(input, " ")
    {dim_y, dim_x} = grid_from_dim_input(dim_input)
    remaining_n_presents = present_counts_from_input(counts_input)
    %__MODULE__{
      grid: Grid.create(dim_y, dim_x),
      remaining_n_presents: remaining_n_presents,
      n_presents_placed: 0,
      possible_placements: [],  # TODO
    }
  end

  defp grid_from_dim_input(dim_input) do
    [x, y] = String.split(dim_input, ~r{\D}, trim: true)
    {String.to_integer(y), String.to_integer(x)}
  end

  defp present_counts_from_input(counts_input) do
    counts_input
    |> Enum.map(&String.to_integer/1)
    |> List.to_tuple()
  end
end
