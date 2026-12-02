defmodule Robot do
  @moduledoc """
  Documentation for `Robot`.
  """

  @doc """
  Find the distance the robot travels for the given program.

  ## Parameters

  - `program`: the list of waypoints (tuples)

  ## Returns

  the total distance the robot travelled
  """
  @spec program_distance([{integer(), integer()}]) :: integer()
  def program_distance(program) do
    program
    |> Enum.reduce({0, 0}, fn waypoint, {robot_i, d} ->
      move_robot({robot_i, d}, waypoint)
    end)
    |> elem(1)
  end

  defp move_robot({robot_i, d}, {_, way_i}) do
    dd = index_distance(robot_i, way_i)
    {
      rem(robot_i + dd, 6),  # new robot index
      d + dd,                # updated distance travelled
    }
  end

  @doc """
  Find the distance between two waypoint indexes.

  The six waypoints are in a circle, so this function essentially performs
  modulo-6 addition.

  ## Parameters

  - `a`: current waypoint index
  - `b`: next waypoint index

  ## Returns

  the distance from `a` to `b`

  ## Examples

      iex> Robot.index_distance(0, 3)
      3
      iex> Robot.index_distance(0, 0)
      6
      iex> Robot.index_distance(2, 1)
      5
  """
  @spec index_distance(integer(), integer()) :: integer()
  def index_distance(a, b) do
    cond do
      a < b  -> b - a
      a == b -> 6
      a > b  -> (b + 6) - a
    end
  end

  import Robot.Parser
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
    |> program_distance()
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
