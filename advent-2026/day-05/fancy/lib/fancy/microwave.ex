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
  def execute(acc, {:app, n, _}), do: acc * 10 + n
  def execute(acc, {:mult, n, _}), do: acc * n
  def execute(acc, {:div, n, _}), do: div(acc, n)
  def execute(acc, {:repl, d1, d2}) do
    Integer.to_charlist(acc)
    |> Enum.map(fn c ->
      if c == (d1 + ?0), do: (d2 + ?0), else: c
    end)
    |> List.to_integer()
  end
  def execute(acc, {:oct, _, _}) do
    Integer.to_string(acc, 8)
    |> String.to_integer()
  end
  def execute(acc, {:bksp, _, _}), do: div(acc, 10)
end
