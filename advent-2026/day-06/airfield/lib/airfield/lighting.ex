defmodule Airfield.Lighting do
  @moduledoc """
  Documentation for `Lighting`.
  """

  defstruct graph: %{}, pos_of: %{}, id_of: %{}

  @type position :: {integer(), integer()}
  @type pos_tt :: %{Airfield.Parser.node_id() => position()}
  @type id_tt :: %{position() => Airfield.Parser.node_id()}
  @type t :: %__MODULE__{
    graph: Airfield.Parser.graph(),
    pos_of: pos_tt(),
    id_of: id_tt(),
  }

  @doc ~S"""
  Construct a lighting grid from a lighting connection graph.

  ## Parameters

  - `graph`: the lighting connection graph

  ## Returns

  the `Lighting` grid struct
  """
  @spec node_grid(Airfield.Parser.graph()) :: t()
  def node_grid(graph) do
    %__MODULE__{graph: graph}
    |> find_any_corner()
    |> set_corner_as_origin()
    |> find_origin_neighbors()
    |> set_two_edges()
    |> set_all_rows()
  end

  # finds the node ID of any corner node
  defp find_any_corner(lit) do
    lit.graph
    |> Enum.find(fn {_id, ms} -> MapSet.size(ms) == 2 end)
    |> then(fn {k, _v} -> {lit, k} end)
  end

  # record the given node ID as being at the (0,0) origin
  defp set_corner_as_origin({lit, id}) do
    set_node_position(lit, id, {0, 0})
  end

  defp set_node_position(lit, id, pos) do
    %{lit |
      pos_of: Map.put(lit.pos_of, id, pos),
      id_of: Map.put(lit.id_of, pos, id),
    }
  end

  # find the node IDs of the two nodes that connect to the origin
  defp find_origin_neighbors(lit) do
    origin_id = lit.id_of[{0, 0}]
    lit.graph[origin_id]
    |> MapSet.to_list()
    |> then(fn edge_ids -> {lit, origin_id, edge_ids} end)
  end

  # record the positions of the node IDs on the top and left edges
  # (it's arbitrary which is which)
  defp set_two_edges({lit, origin_id, [top_id, left_id]}) do
    lit
    |> set_next_edge_node(origin_id, top_id, next_edge_id(lit, origin_id, top_id), {0, 1})
    |> set_next_edge_node(origin_id, left_id, next_edge_id(lit, origin_id, left_id), {1, 0})
  end

  # record the position of each edge node ID, continuing to the end of
  # the edge
  defp set_next_edge_node(lit, _from_id, nil, _to_id, {_dy, _dx}), do: lit
  defp set_next_edge_node(lit, from_id, curr_id, to_id, {dy, dx}) do
    {y, x} = lit.pos_of[from_id]
    lit
    |> set_node_position(curr_id, {y + dy, x + dx})
    |> set_next_edge_node(curr_id, to_id, next_edge_id(lit, curr_id, to_id), {dy, dx})
  end

  # find the next edge node ID, given the previous and current one;
  # returns `nil` when we hit the corner and there are no more edge nodes
  defp next_edge_id(_lit, _from_id, nil), do: nil
  defp next_edge_id(lit, from_id, curr_id) do
    if MapSet.size(lit.graph[curr_id]) == 2 do
      nil
    else
      lit.graph[curr_id]
      |> Enum.reject(&(&1 == from_id))
      |> Enum.find(fn id ->
        MapSet.size(lit.graph[id]) < 4
      end)
    end
  end

  # record the positions of the node IDs on all remaining rows
  defp set_all_rows(lit) do
    lit
    |> set_next_node({1, 1}, lit.id_of[{1, 0}], lit.id_of[{0, 1}])
  end

  # once the top and left edges are recorded, we can start
  # "triangulating" to find all the remaining ones -- if we
  # progress from left to right, then dropping down to the next
  # row, a given node y,x will always have the two numbered
  # nodes recorded, so we can find it uniquely from the graph
  #
  # +---+  +---+
  # |   |--| 1 |
  # +---+  +---+
  #   |      |
  # +---+  +---+
  # | 2 |--|y,x|
  # +---+  +---+
  #
  defp set_next_node(lit, {_y, _x}, nil, _ur_node_id) do
    # reached end of grid; can stop now
    lit
  end
  defp set_next_node(lit, {y, _x}, _ll_node_id, nil) do
    # reached end of row; drop down to next row
    set_next_node(lit, {y + 1, 1}, lit.id_of[{y + 1, 0}], lit.id_of[{y, 1}])
  end
  defp set_next_node(lit, {y, x}, ll_node_id, ur_node_id) do
    curr_id = find_intersecting_node_id(lit, ll_node_id, ur_node_id)
    lit
    |> set_node_position(curr_id, {y, x})
    |> set_next_node({y, x + 1}, curr_id, lit.id_of[{y - 1, x + 1}])
  end

  # find the node ID that both the given nodes connect to, **and**
  # that has not yet been recorded; it will be the starred one, which
  # is the next one in the current row
  #
  # +---+  +---+
  # |   |--| UR|
  # +---+  +---+
  #   |      |
  # +---+  +---+
  # | LL|--| * |
  # +---+  +---+
  #
  defp find_intersecting_node_id(lit, ll_node_id, ur_node_id) do
    ll_ms = Map.fetch!(lit.graph, ll_node_id)
    ur_ms = Map.fetch!(lit.graph, ur_node_id)
    MapSet.intersection(ll_ms, ur_ms)
    |> MapSet.to_list()
    |> Enum.find(fn id ->
      lit.pos_of[id] == nil
    end)
  end

  @doc ~S"""
  Return a lighting grid as a 2D matrix of node IDs.

  ## Parameters

  - `lit`: the `Lighting` grid struct

  ## Returns

  a 2D matrix of node IDs (list of node ID lists)
  """
  @spec grid_to_matrix(t()) :: [[Airfield.Parser.node_id()]]
  def grid_to_matrix(lit) do
    {y, x} = dimensions(lit)
    0..(y-1)
    |> Enum.reduce([], fn i, row_acc ->
      row = for j <- 0..(x-1), do: lit.id_of[{i, j}]
      [row | row_acc]
    end)
    |> Enum.reverse()
  end

  defp dimensions(lit) do
    map_size(lit.pos_of)
    |> :math.sqrt()
    |> trunc()
    |> then(&({&1, &1}))
  end

  @doc ~S"""
  Return the node ID of the center element in a lighting grid.

  ## Parameters

  - `lit`: the `Lighting` grid struct

  ## Returns

  the center node ID
  """
  @spec center_node_id(t()) :: Airfield.Parser.node_id()
  def center_node_id(lit) do
    {y, x} = dimensions(lit)
    lit.id_of[{div(y, 2), div(x, 2)}]
  end
end
