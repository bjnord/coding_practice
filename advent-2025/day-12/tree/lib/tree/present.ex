defmodule Tree.Present do
  @doc """
  Present functions.
  """

  defstruct orientations: []

  @type t :: %__MODULE__{
    orientations: [%{{non_neg_integer(), non_neg_integer()} => integer()}],
  }

  @doc """
  Construct a present from a puzzle input string.
  """
  @spec from_input_string(String.t()) :: __MODULE__.t()
  def from_input_string(input) do
    orientations =
      input
      |> parse_lines()
      |> orientations()
    %__MODULE__{
      orientations: orientations,
    }
  end

  defp parse_lines(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.drop(1)
    |> Enum.with_index()
    |> Enum.map(&parse_line/1)
    |> List.flatten()
    |> Enum.into(%{})
  end

  defp parse_line({line, y}) do
    line
    |> String.to_charlist()
    |> Enum.with_index()
    |> Enum.filter(fn {ch, _x} -> ch == ?# end)
    |> Enum.map(fn {ch, x} -> {{y, x}, ch} end)
  end

  defp orientations(pos_map) do
    [
      {false, 0}, {false, 1}, {false, 2}, {false, 3},
       {true, 0},  {true, 1},  {true, 2},  {true, 3},
    ]
    |> Enum.map(fn xform -> transform(pos_map, xform) end)
    |> Enum.uniq()
  end

  def transform(pos_map, {flip, n_rotations}) do
    pos_map = if flip, do: flip(pos_map), else: pos_map
    1..n_rotations//1
    |> Enum.reduce(pos_map, fn _i, acc -> rotate(acc) end)
  end

  # (doesn't matter which axis we flip on, because _e.g._
  # horizontal flip = vertical flip + 2 rotations)
  def flip(pos_map) do
    pos_map
    |> Map.keys()
    |> Enum.map(fn {y, x} ->
      case y do
        0 -> {{2, x}, ?#}
        1 -> {{y, x}, ?#}
        2 -> {{0, x}, ?#}
      end
    end)
    |> Enum.into(%{})
  end

  def rotate(pos_map) do
    pos_map
    |> Map.keys()
    |> Enum.map(fn {y, x} ->
      case {y, x} do
        {0, 0} -> {{0, 2}, ?#}
        {0, 2} -> {{2, 2}, ?#}
        {2, 2} -> {{2, 0}, ?#}
        {2, 0} -> {{0, 0}, ?#}
        {0, 1} -> {{1, 2}, ?#}
        {1, 2} -> {{2, 1}, ?#}
        {2, 1} -> {{1, 0}, ?#}
        {1, 0} -> {{0, 1}, ?#}
        {1, 1} -> {{y, x}, ?#}
      end
    end)
    |> Enum.into(%{})
  end
end
