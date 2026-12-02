defmodule Inventory do
  @moduledoc """
  Documentation for `Inventory`.
  """

  @doc """
  Find the three most common container IDs in the provided list.

  ## Parameters

  - `ids`: the list of container IDs

  ## Returns

  the three most common container IDs (in undefined order)

  ## Example

      iex> Inventory.top_3(["6", "1", "5", "1", "4", "2", "2", "3", "3", "2", "1", "1"]) |> Enum.sort()
      ["1", "2", "3"]
  """
  @spec top_3([String.t()]) :: [String.t()]
  def top_3(ids) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end, :desc)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
  end

  @doc """
  Find the three least common container IDs in the provided list.

  ## Parameters

  - `ids`: the list of container IDs

  ## Returns

  the three least common container IDs (in undefined order)

  ## Example

      iex> Inventory.bottom_3(["1", "1", "5", "1", "4", "2", "2", "3", "3", "2", "1", "5"]) |> Enum.sort()
      ["3", "4", "5"]
  """
  @spec bottom_3([String.t()]) :: [String.t()]
  def bottom_3(ids) do
    ids
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
  end

  import Inventory.Parser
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
    |> top_3()
    |> Enum.map(&String.to_integer/1)
    |> Enum.product()
    |> IO.inspect(label: "Part 1 answer is")
  end

  @doc """
  Process input file and display part 2 solution.
  """
  def part2(input_path) do
    parse_input_file(input_path)
    |> bottom_3()
    |> Enum.map(&String.to_integer/1)
    |> Enum.product()
    |> IO.inspect(label: "Part 2 answer is")
  end
end
