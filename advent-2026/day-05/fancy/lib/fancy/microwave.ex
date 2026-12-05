defmodule Fancy.Microwave do
  @moduledoc """
  Documentation for `Microwave`.
  """

  @type operation() :: atom()
  @type operand() :: integer()
  @type instruction() :: {operation(), operand(), operand()}

  @doc ~S"""
  Execute a microwave instruction (button press).

  ## Parameters

  - `acc`: the current displayed value
  - `instruction`: the instruction to execute

  ## Returns

  the new displayed value

  ## Examples

      iex> execute(5, {:app, 3, nil})
      53
      iex> execute(9, {:oct, nil, nil})
      11
  """
  @spec execute(integer(), instruction()) :: integer()
  def execute(acc, {:app, _n, _}) when acc > 999, do: acc
  def execute(acc, {:app, n, _}), do: acc * 10 + n
  def execute(acc, {:mult, n, _}) do
    if (acc * n) > 9999, do: acc, else: acc * n
  end
  def execute(acc, {:div, n, _}), do: div(acc, n)
  def execute(acc, {:repl, d1, d2}) do
    Integer.to_charlist(acc)
    |> Enum.map(fn c ->
      if c == (d1 + ?0), do: (d2 + ?0), else: c
    end)
    |> List.to_integer()
  end
  def execute(acc, {:oct, _, _}) when acc > 0o7777, do: acc
  def execute(acc, {:oct, _, _}) do
    Integer.to_string(acc, 8)
    |> String.to_integer()
  end
  def execute(acc, {:bksp, _, _}), do: div(acc, 10)

  @doc ~S"""
  Find reachable values for the given set of instructions (buttons)
  with **a limited number** of button presses.

  ## Parameters

  - `instructions`: the instructions (possible button presses)
  - `limit`: maximum number of button presses

  ## Returns

  all values reachable using the max number of button presses
  """
  @spec reachables([instruction()], integer()) :: [integer()]
  def reachables(instructions, limit) do
    for p <- 1..limit do
      instructions
      |> permutations_with_dups(p)
      |> Enum.map(&(run(&1, 0)))
    end
    |> Enum.concat()
    |> Enum.uniq()
    |> Enum.sort()
  end

  @doc ~S"""
  Execute a sequence of microwave instructions (button presses).

  ## Parameters

  - `instructions`: the instructions (button presses)
  - `acc`: the initial displayed value

  ## Returns

  the new displayed value
  """
  @spec run([instruction()], integer()) :: integer()
  def run([], acc), do: acc
  def run([inst | rem], acc) do
    run(rem, execute(acc, inst))
  end

  defp permutations_with_dups(instructions, n) do
    1..n
    |> Enum.reduce([[]], fn _, acc ->
      for inst <- instructions,
        acc_el <- acc do
          [inst | acc_el]
        end
    end)
  end

  @doc ~S"""
  Find reachable values for the given set of instructions (buttons)
  with **an unlimited number** of button presses.

  ## Parameters

  - `instructions`: the instructions (possible button presses)

  ## Returns

  all values reachable using any number of button presses
  """
  @spec reachables([instruction()]) :: [integer()]
  def reachables(instructions) do
    seen = MapSet.new([0])
    do_reachable(instructions, [0], seen)
    |> MapSet.to_list()
  end

  defp do_reachable(_instructions, [], seen), do: seen
  defp do_reachable(instructions, values, seen) do
    new_values =
      values
      |> Enum.map(fn v -> button_results(instructions, v) end)
      |> Enum.concat()
      |> Enum.uniq()
      |> Enum.reject(fn v -> MapSet.member?(seen, v) end)
    new_seen =
      new_values
      |> Enum.reduce(seen, fn v, acc -> MapSet.put(acc, v) end)
    do_reachable(instructions, new_values, new_seen)  # tail recursion
  end

  defp button_results(instructions, value) do
    instructions
    |> Enum.map(fn inst -> execute(value, inst) end)
  end
end
