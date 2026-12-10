defmodule Parlor.PCB do
  @moduledoc """
  PCB functions for `Parlor`.
  """

  alias Train.Grid

  @doc ~S"""
  Connect all deduced traces.

  ## Parameters

  - `grid`: the `Grid`

  ## Returns

  a `Grid` with deduced traces filled in
  """
  @spec connect_traces(Grid.t()) :: Grid.t()
  def connect_traces(grid) do
    grid
    |> connect_corners()
    |> deduce_and_connect_traces(4)
  end

  defp connect_corners(grid) do
    {h, w} = {grid.size.y, grid.size.x}
    grid =
      grid
      |> Grid.put({0, 0}, ?F)
      |> Grid.put({0, w-1}, ?7)
      |> Grid.put({h-1, 0}, ?L)
      |> Grid.put({h-1, w-1}, ?J)
    grid
  end

  defp deduce_and_connect_traces(grid, 0) do
    grid
  end
  defp deduce_and_connect_traces(grid, _n_connected) do
    {n_connected, grid} =
      grid
      |> filled_squares()
      |> Enum.reduce({0, grid}, fn {y, x}, {n_connected, acc} ->
        {n_new, new_acc} = deduce_and_connect_traces_of_neighbors(acc, {y, x})
        {n_connected + n_new, new_acc}
      end)
    deduce_and_connect_traces(grid, n_connected)
  end

  # TODO move this to `Grid` module
  defp filled_squares(grid), do: Grid.keys(grid)

  defp deduce_and_connect_traces_of_neighbors(grid, {y, x}) do
    grid
    |> Grid.cardinals_of({y, x})
    |> Enum.reject(fn pos -> Grid.get(grid, pos) end)
    |> Enum.reduce({0, grid}, fn {y, x}, {n_connected, acc} ->
      {n_new, new_acc} = deduce_and_connect_traces_of_pos(acc, {y, x})
      {n_connected + n_new, new_acc}
    end)
  end

  defp deduce_and_connect_traces_of_pos(grid, pos) do
    connect_traces(grid, pos, find_connectable_offsets(grid, pos))
  end

  defp find_connectable_offsets(grid, {y, x}) do
    grid
    |> Grid.cardinals_of({y, x})
    |> Enum.map(fn {y2, x2} ->
      {{y2 - y, x2 - x}, Grid.get(grid, {y2, x2})}
    end)
    |> Enum.reject(fn {delta, ch} -> blocked?(delta, ch) end)
    |> Enum.sort_by(fn {_delta, ch} -> !is_nil(ch) end)  # bring nils to the front
  end

  defp blocked?({_y, _x}, ?#), do: true
  defp blocked?({-1, 0}, ?J), do: true
  defp blocked?({-1, 0}, ?-), do: true
  defp blocked?({-1, 0}, ?L), do: true
  defp blocked?({0, 1}, ?L), do: true
  defp blocked?({0, 1}, ?|), do: true
  defp blocked?({0, 1}, ?F), do: true
  defp blocked?({1, 0}, ?7), do: true
  defp blocked?({1, 0}, ?-), do: true
  defp blocked?({1, 0}, ?F), do: true
  defp blocked?({0, -1}, ?J), do: true
  defp blocked?({0, -1}, ?|), do: true
  defp blocked?({0, -1}, ?7), do: true
  defp blocked?(_, _), do: false

  defp connect_traces(grid, _pos, [{_d1, nil}, {_d2, nil}, {_d3, nil}, {_d4, nil}]) do
    {0, grid}
  end
  defp connect_traces(grid, pos, [{_d1, nil}, {d2, ch2}, {d3, ch3}, {d4, ch4}]) do
    connect_traces(grid, pos, [{d2, ch2}, {d3, ch3}, {d4, ch4}])
  end
  defp connect_traces(grid, _pos, [{_d1, _}, {_d2, _}, {_d3, _}, {_d4, _}]) do
    {0, grid}
  end
  #
  defp connect_traces(grid, _pos, [{_d1, nil}, {_d2, nil}, {_d3, _}]) do
    {0, grid}
  end
  defp connect_traces(grid, pos, [{_d1, nil}, {d2, ch2}, {d3, ch3}]) do
    connect_traces(grid, pos, [{d2, ch2}, {d3, ch3}])
  end
  defp connect_traces(grid, _pos, [{_d1, _}, {_d2, _}, {_d3, _}]) do
    {0, grid}
  end
  #
  defp connect_traces(grid, pos, [{{-1, 0}, _}, {{0, 1}, _}]) do
    {1, Grid.put(grid, pos, ?L)}
  end
  defp connect_traces(grid, pos, [{{0, 1}, _}, {{-1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?L)}
  end
  #
  defp connect_traces(grid, pos, [{{-1, 0}, _}, {{1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?|)}
  end
  defp connect_traces(grid, pos, [{{1, 0}, _}, {{-1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?|)}
  end
  #
  defp connect_traces(grid, pos, [{{-1, 0}, _}, {{0, -1}, _}]) do
    {1, Grid.put(grid, pos, ?J)}
  end
  defp connect_traces(grid, pos, [{{0, -1}, _}, {{-1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?J)}
  end
  #
  defp connect_traces(grid, pos, [{{0, 1}, _}, {{1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?F)}
  end
  defp connect_traces(grid, pos, [{{1, 0}, _}, {{0, 1}, _}]) do
    {1, Grid.put(grid, pos, ?F)}
  end
  #
  defp connect_traces(grid, pos, [{{0, 1}, _}, {{0, -1}, _}]) do
    {1, Grid.put(grid, pos, ?-)}
  end
  defp connect_traces(grid, pos, [{{0, -1}, _}, {{0, 1}, _}]) do
    {1, Grid.put(grid, pos, ?-)}
  end
  #
  defp connect_traces(grid, pos, [{{1, 0}, _}, {{0, -1}, _}]) do
    {1, Grid.put(grid, pos, ?7)}
  end
  defp connect_traces(grid, pos, [{{0, -1}, _}, {{1, 0}, _}]) do
    {1, Grid.put(grid, pos, ?7)}
  end
  #
  defp connect_traces(grid, _pos, [{_d1, _}]) do
    {0, grid}
  end

  @doc ~S"""
  Return the print time for a PCB.

  ## Parameters

  - `grid`: the `Grid`

  ## Returns

  the print time (microseconds)
  """
  @spec print_time(Grid.t()) :: integer()
  def print_time(grid) do
    grid
    |> filled_squares()
    |> Enum.reduce(0, fn pos, acc ->
      acc + (trace_print_time(Grid.get(grid, pos)) * position_factor(pos))
    end)
  end

  @doc ~S"""
  Return the position factor for a square.

  "The position factor starts at 1; it goes up by 1 for each tile between
  this tile and the top edge of the board, and it goes up by 1000 for
  each tile between this tile and the left edge of the board."

  ## Parameters

  - `{y, x}`: the square's position

  ## Returns

  the position factor

  ## Examples
      iex> position_factor({0, 0})
      1
      iex> position_factor({25, 2})
      2026
  """
  @spec position_factor({integer(), integer()}) :: integer()
  def position_factor({y, x}) do
    1 + y + (x * 1000)
  end

  defp trace_print_time(?#), do: 0
  defp trace_print_time(?|), do: 2
  defp trace_print_time(?-), do: 3
  defp trace_print_time(?F), do: 5
  defp trace_print_time(?7), do: 7
  defp trace_print_time(?L), do: 11
  defp trace_print_time(?J), do: 13
end
