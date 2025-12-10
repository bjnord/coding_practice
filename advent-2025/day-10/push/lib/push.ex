defmodule Push do
  @moduledoc """
  Documentation for `Push`.
  """

  import Bitwise
  alias Push.Machine
  import Push.Parser
  import Decor.CLI

  @doc """
  Find the minimum button pushes to get the indicator lights into the
  required pattern.
  """
  @spec min_button_pushes(Machine.t()) :: integer()
  def min_button_pushes(machine) do
    min_button_pushes_step(machine, [0b0], 0)
  end

  defp min_button_pushes_step(machine, states, n_pushes) do
    {found, new_states} =
      states
      |> Enum.reduce_while({false, []}, fn state, {_found, acc} ->
        new_states = push_buttons(state, machine.buttons)
        if Enum.find(new_states, fn s -> s == machine.lights end) do
          {:halt, {true, []}}
        else
          {:cont, {false, [new_states | acc]}}
        end
      end)
    if found do
      n_pushes + 1
    else
      min_button_pushes_step(machine, List.flatten(new_states), n_pushes + 1)
    end
  end

  defp push_buttons(state, buttons) do
    buttons
    |> Enum.map(fn b -> bxor(b, state) end)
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
    |> Enum.map(&Push.min_button_pushes/1)
    |> Enum.sum()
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
