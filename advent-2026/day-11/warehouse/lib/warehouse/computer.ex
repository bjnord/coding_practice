defmodule Warehouse.Computer do
  @moduledoc """
  Computer for `Warehouse`.
  """

  alias Warehouse.Parser

  @doc ~S"""
  Run a program (list of instructions).

  ## Parameters

  - `program`: the list of instructions to run
  - `acc`: the initial accumulator value

  ## Returns

  the final accumulator value
  """
  @spec run([Parser.instruction()], integer()) :: integer()
  def run(program, acc) do
    program
    |> Enum.reduce(acc, fn inst, acc ->
      execute(inst, acc)
    end)
  end

  @doc ~S"""
  Run a single instruction.

  ## Parameters

  - `inst`: the instruction to run
  - `acc`: the input accumulator value

  ## Returns

  the output accumulator value
  """
  @spec execute(Parser.instruction(), integer()) :: integer()
  def execute(inst, acc) do
    inst
    |> evaluate_conditional(acc)
    |> execute_instruction(acc)
  end

  defp evaluate_conditional({op1, op, op2, nil, _comp1}, _acc) do
    {op1, op, op2}
  end
  defp evaluate_conditional({op1, op, op2, :<, comp}, acc) do
    if acc < comp, do: {op1, op, op2}, else: nil
  end
  defp evaluate_conditional({op1, op, op2, :>, comp}, acc) do
    if acc > comp, do: {op1, op, op2}, else: nil
  end

  defp execute_instruction(nil, acc), do: acc
  defp execute_instruction({:acc, :+, op2}, acc), do: acc + op2
  defp execute_instruction({op1, :-, :acc}, acc), do: op1 - acc
end
