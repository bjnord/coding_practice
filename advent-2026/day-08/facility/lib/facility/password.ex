defmodule Facility.Password do
  @moduledoc """
  Password generation for `Facility`.
  """

  alias Facility.Parser

  @doc ~S"""
  Generate a password from the given parameters.

  ## Parameters

  - `parameters`: the facility parameters

  ## Returns

  the password
  """
  @spec generate(Parser.parameters()) :: String.t()
  def generate({seed, start, len}) do
    do_step(Enum.reverse(seed), length(seed), 1, seed, (start + len))
    |> Enum.drop(start - 1)
    |> Enum.take(len)
    |> List.to_string()
  end

  defp do_step(password, len, _step, _seed, limit) when len >= limit do
    Enum.reverse(password)
  end
  defp do_step(password, len, step, seed, limit) do
    Enum.reverse(password)
    |> Enum.drop(step - 1)
    |> Enum.take(step)
    |> Enum.reverse()
    |> Enum.reduce(password, fn ch, acc -> [ch | acc] end)
    |> then(&(do_step(&1, len + step, step + 1, seed, limit)))
  end
end
