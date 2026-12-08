defmodule Volcano.Walk do
  @moduledoc """
  Walking for `Volcano`.
  """

  alias Volcano.Parser

  @doc ~S"""
  Follow instructions to find the shovel location.

  ## Parameters

  - `instructions`: the instructions

  ## Returns

  the Y,X tuple of the shovel's location
  """
  @spec find_shovel([Parser.instruction()]) :: {integer(), integer()}
  def find_shovel(instructions) do
    follow_next_instruction(["SHOVEL"], inst_map_from(instructions), %{})
  end

  defp inst_map_from(instructions) do
    instructions
    |> Enum.reduce(%{}, fn inst, acc ->
      [loc | inst] = Tuple.to_list(inst)
      Map.put(acc, loc, List.to_tuple(inst))
    end)
  end

  defp follow_next_instruction([], _inst_map, pos) do
    pos["SHOVEL"]
  end
  defp follow_next_instruction([loc | rest], inst_map, pos) do
    cond do
      pos[loc] ->
        follow_next_instruction(rest, inst_map, pos)
      true ->
        {rest, pos} = process_instruction(loc, rest, inst_map, pos)
        follow_next_instruction(rest, inst_map, pos)
    end
  end

  defp process_instruction(loc, rest, inst_map, pos) do
    unknowns = find_unknowns_of_location(loc, inst_map, pos)
    cond do
      unknowns == [] ->
        compute_and_store_location(loc, rest, inst_map, pos)
      true ->
        {unknowns ++ [loc | rest], pos}
    end
  end

  defp find_unknowns_of_location(loc, inst_map, pos) do
    find_unknowns_of_instruction(inst_map[loc], pos)
  end

  defp find_unknowns_of_instruction({:at, {_y, _x}, nil}, _pos), do: []
  defp find_unknowns_of_instruction({:between, a, b}, pos) do
    cond do
      pos[a] && pos[b] ->
        []
      pos[a] ->
        [b]
      pos[b] ->
        [a]
      true ->
        [a, b]
    end
  end
  defp find_unknowns_of_instruction({:offset, {_dy, _dx}, a}, pos) do
    if pos[a], do: [], else: [a]
  end

  defp compute_and_store_location(loc, rest, inst_map, pos) do
    {rest, Map.put(pos, loc, compute_location_using_instruction(inst_map[loc], pos))}
  end

  defp compute_location_using_instruction({:at, {y, x}, nil}, _pos) do
    {y, x}
  end
  defp compute_location_using_instruction({:between, a, b}, pos) do
    {ay, ax} = pos[a]
    {by, bx} = pos[b]
    {div(ay + by, 2), div(ax + bx, 2)}
  end
  defp compute_location_using_instruction({:offset, {dy, dx}, a}, pos) do
    {ay, ax} = pos[a]
    {ay + dy, ax + dx}
  end
end
