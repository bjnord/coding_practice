defmodule Airfield.Lighting do
  @moduledoc """
  Documentation for `Lighting`.
  """

  defstruct graph: %{}, size: {0, 0}, pos_of: %{}, id_of: %{}

  @type position :: {integer(), integer()}
  @type pos_tt :: %{Airfield.Parser.node_id() => position()}
  @type id_tt :: %{position() => Airfield.Parser.node_id()}
  @type t :: %__MODULE__{
    graph: Airfield.Parser.graph(),
    size: position(),
    pos_of: pos_tt(),
    id_of: id_tt(),
  }

  @type translation :: {boolean(), boolean(), position()}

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
    |> set_dimensions()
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

  defp set_dimensions(lit) do
    %{lit | size: dimensions(lit)}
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
    {h, w} = lit.size
    0..(h-1)
    |> Enum.reduce([], fn i, row_acc ->
      row = for j <- 0..(w-1), do: lit.id_of[{i, j}]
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
    {h, w} = lit.size
    lit.id_of[{div(h, 2), div(w, 2)}]
  end

  @doc ~S"""
  Calculate a translation specification.

  ## Parameters

  - `lit`: the `Lighting` grid struct
  - `positions`: the required `{y, x}` positions of the first three light IDs (1, 2, 3)

  ## Returns

  a tuple containing the translation specification, with these elements:
  - `flip_y` (boolean)
  - `flip_x` (boolean)
  - `{dy, dx}` (offset integers)
  """
  @spec find_translation(t(), [position()]) :: translation()
  def find_translation(lit, positions) do
    pos_pairs = form_position_pairs(lit, positions)
    pos_pairs
    |> find_translation_from_pairs(lit)
    |> add_delta(lit, pos_pairs)
  end

  defp add_delta({flip_y, flip_x}, lit, pos_pairs) do
    adjusted_pos_pairs = adjust_pairs(pos_pairs, lit, {flip_y, flip_x})
    delta = delta_of_first(adjusted_pos_pairs)
    {flip_y, flip_x, delta}
  end

  # this makes a list of tuples which are:
  #   `{parsed_position, required_position}`
  # the correct translation spec has to work on all of them
  defp form_position_pairs(lit, positions) do
    [3, 2, 1]
    |> Enum.reduce([], fn id, acc ->
      [lit.pos_of[id] | acc]
    end)
    |> Enum.zip(positions)
  end

  defp find_translation_from_pairs(pos_pairs, lit) do
    all_translations()
    |> Enum.find(fn trans -> translation_works?(pos_pairs, lit, trans) end)
  end

  defp all_translations() do
    # `{flip_y, flip_x}`
    [
      {false, false},
      {true, false},
      {false, true},
      {true, true},
    ]
  end

  defp translation_works?(pos_pairs, lit, trans) do
    adjusted_pos_pairs = adjust_pairs(pos_pairs, lit, trans)
    delta = delta_of_first(adjusted_pos_pairs)
    adjusted_pos_pairs
    |> Enum.all?(&(translation_works_for_pair?(&1, delta)))
  end

  defp adjust_pairs(pos_pairs, lit, {flip_y, flip_x}) do
    pos_pairs
    |> flip_y(lit, flip_y)
    |> flip_x(lit, flip_x)
  end

  defp flip_y(pos_pairs, _lit, false), do: pos_pairs
  defp flip_y(pos_pairs, lit, true) do
    pos_pairs
    |> Enum.map(fn {par_pos, req_pos} ->
      {flip_y_pos(par_pos, lit.size, true), req_pos}
    end)
  end

  defp flip_y_pos({y, x}, {_h, _w}, false), do: {y, x}
  defp flip_y_pos({y, x}, {h, _w}, true), do: {h - y - 1, x}

  defp flip_x(pos_pairs, _lit, false), do: pos_pairs
  defp flip_x(pos_pairs, lit, true) do
    pos_pairs
    |> Enum.map(fn {par_pos, req_pos} ->
      {flip_x_pos(par_pos, lit.size, true), req_pos}
    end)
  end

  defp flip_x_pos({y, x}, {_h, _w}, false), do: {y, x}
  defp flip_x_pos({y, x}, {_h, w}, true), do: {y, w - x - 1}

  defp delta_of_first([{{par_y, par_x}, {req_y, req_x}} | _rest]) do
    {req_y - par_y, req_x - par_x}
  end

  defp translation_works_for_pair?({{par_y, par_x}, {req_y, req_x}}, {dy, dx}) do
    ((par_y + dy) == req_y) && ((par_x + dx) == req_x)
  end

  @doc ~S"""
  Calculate the position of a light for the provided translation specification.

  ## Parameters

  - `lit`: the `Lighting` grid struct
  - `id`: the light ID
  - `trans`: a tuple containing the translation specification, with these elements:
    - `flip_y` (boolean)
    - `flip_x` (boolean)
    - `{dy, dx}` (integers)

  ## Returns

  the `{y, x}` position of the requested light ID
  """
  @spec translated_position_of(t(), integer(), translation()) :: position()
  def translated_position_of(lit, id, {flip_y, flip_x, delta}) do
    lit.pos_of[id]
    |> flip_y_pos(lit.size, flip_y)
    |> flip_x_pos(lit.size, flip_x)
    |> translate_pos(delta)
  end

  defp translate_pos({y, x}, {dy, dx}), do: {y + dy, x + dx}
end
