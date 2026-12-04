defmodule Shipping.Barcode do
  @moduledoc """
  Parsing for `Shipping`.
  """

  @doc ~S"""
  Generate the printer instruction for a barcode.

  ## Parameters

  - a barcode descriptor: a tuple containing:
    - barcode length
    - number of colors used
    - `Map` of known barcode colors: key = position index, value = color

  ## Returns

  the printer instruction: a tuple containing:
  - pattern length
  - color pattern (charlist)
  """
  # TODO import the type for the param; make a type for the return
  @spec instruction(Shipping.Parser.barcode_descriptor()) :: {integer(), [integer()]}
  def instruction({len, n_colors, barcode}) do
    instruction_worker({len, n_colors, barcode}, n_colors)
  end

  defp instruction_worker({_len, 0, _barcode}, 0), do: {1, ~c"r"}

  defp instruction_worker({_len, 1, barcode}, 1) do
    {_n, c} = Enum.at(barcode, 0)
    {1, [c]}
  end

  # (should not happen:)
  defp instruction_worker({len, _n_colors, barcode}, mod) when mod > len do
    patt =
      0..(len-1)
      |> Enum.map(&(Map.get(barcode, &1, ??)))
    raise "no solution found: len=#{len} barcode=#{patt}"
  end

  defp instruction_worker({len, n_colors, barcode}, mod) do
    inst_map =
      0..(len-1)
      |> Enum.reduce(%{}, fn i, inst_acc ->
        c = Map.get(barcode, i)
        j = rem(i, mod)
        cond do
          !c -> inst_acc
          conflicts?(inst_acc, j, c) -> %{-1 => ?X}
          true -> Map.put(inst_acc, j, c)
        end
      end)
    if !Map.has_key?(inst_map, -1) do
      {mod, charlist_of(inst_map, mod)}
    else
      # (tail-call recursion:)
      instruction_worker({len, n_colors, barcode}, mod + 1)
    end
  end

  defp conflicts?(inst_map, j, c) do
    cond do
      !c -> false
      !Map.has_key?(inst_map, j) -> false
      Map.get(inst_map, j) == c -> false
      true -> true
    end
  end

  defp charlist_of(inst_map, mod) do
    0..(mod-1)
    |> Enum.map(&(Map.get(inst_map, &1, ?r)))
  end
end
