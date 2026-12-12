defmodule Airfield do
  @moduledoc """
  Documentation for `Airfield`.
  """

  alias Airfield.Lighting
  import Airfield.Parser
  import Train.CLI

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
    |> Lighting.node_grid()
    |> Lighting.center_node_id()
    |> IO.inspect(label: "Part 1 answer is")
  end

  @doc """
  Process input file and display part 2 solution.
  """
  def part2(input_path) do
    lit =
      parse_input_file(input_path)
      |> Lighting.node_grid()
    lit
    |> Lighting.find_translation(part2_coordinates())
    |> then(&(Lighting.translated_position_of(lit, 2026, &1)))
    |> then(fn {y, x} -> "#{x},#{y}" end)
    |> IO.inspect(label: "Part 2 answer is")
  end

  defp part2_coordinates() do
    [
      {30, 47},  # light ID 1
      {59, 29},  # light ID 2
      {35, 56},  # light ID 3
    ]
  end
end
