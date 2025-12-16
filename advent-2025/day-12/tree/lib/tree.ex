defmodule Tree do
  @moduledoc """
  Documentation for `Tree`.
  """

  import Tree.Parser
  alias Tree.Region
  import Decor.CLI

  @doc """
  Will the presents fit under the tree region?

  Returns

  `true` if all presents will fit, otherwise `false`
  """
  @spec can_fit_presents?(Region.t()) :: boolean()
  def can_fit_presents?(region) do
    place_presents([region])
  end

  defp place_presents([]), do: false
  defp place_presents([next_region | region_q]) do
    if Region.solved?(next_region) do
      true
    else
      new_regions = place_next_present(next_region)
      new_region_q =
        new_regions
        |> Enum.reduce(region_q, fn r, acc -> [r | acc] end)
      place_presents(new_region_q)  # tail recursion
    end
  end

  # returns list of new regions, each having placed one present (in
  # one of its orientations) on top of the passed-in `region`, and each
  # being viable (not yet solved, and not unsolvable)
  defp place_next_present(region) do
    # try placing one of each remaining needed present type
    region.remaining_n_presents
    |> Tuple.to_list()
    |> Enum.with_index()
    |> Enum.reject(fn {n_presents, _i} -> n_presents <= 0 end)
    |> Enum.map(fn {_n_presents, i} -> {elem(region.presents, i), i} end)
    |> Enum.map(fn {present, i} -> place_present_n(region, present, i) end)
    |> List.flatten()
  end

  # returns list of new regions, each having placed the passed-in `present`
  # (in one of its orientations) on top of the passed-in `region`, and each
  # being viable (not yet solved, and not unsolvable)
  defp place_present_n(region, present, i) do
    touching_placements(region)
    |> Enum.map(fn placement ->
      present.orientations
      |> Enum.filter(fn tile_map -> Region.present_fits?(region, placement, tile_map) end)
      |> Enum.map(fn tile_map -> {placement, tile_map} end)
    end)
    |> List.flatten()
    |> Enum.map(fn {placement, tile_map} -> Region.add_present(region, placement, i, tile_map) end)
    |> tap(&(Enum.each(&1, fn r -> Region.dump(r) end)))
    |> Enum.reject(fn region ->
      # FIXME should never be both; fix `unsolvable?` to check if solved
      !Region.solved?(region) && Region.unsolvable?(region)
    end)
  end

  defp touching_placements(region) do
    region.possible_placements  # TODO should parser store this as a list?
    |> Map.keys()
    |> Enum.filter(fn placement ->
      Region.placement_touches_present?(region, placement)
    end)
  end

  @doc """
  Parse arguments and call puzzle part methods.
  ## Parameters

  - argv: Command-line arguments
  """
  def main(argv) do
    {input_path, opts} = parse_args(argv)
    if Enum.member?(opts[:parts], 1), do: part1(input_path)
    if Enum.member?(opts[:parts], 2), do: part2(input_path)
  end

  @doc """
  Process input file and display part 1 solution.
  """
  def part1(input_path) do
    parse_input_file(input_path)
    |> Enum.count(&can_fit_presents?/1)
    |> IO.inspect(label: "Part 1 answer is")
  end

  @doc """
  Process input file and display part 2 solution.
  """
  def part2(input_path) do
    parse_input_file(input_path)
    nil  # TODO
    |> IO.inspect(label: "Part 2 answer is")
  end
end
