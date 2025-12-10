defmodule Push.Machine do
  @moduledoc """
  Push machine functions.
  """

  import NimbleParsec

  defstruct size: 0, lights: 0b0, buttons: []

  @type t :: %__MODULE__{
    size: integer(),
    lights: integer(),
    buttons: [integer()],
  }

  defparsec :lights,
    ignore(string("["))
    |> ascii_string([?...?., ?#..?#], min: 1)
    |> ignore(string("] "))

  defparsec :buttons,
    repeat(
      ignore(string("("))
      |> ascii_string([?,..?,, ?0..?9], min: 1)
      |> ignore(string(") "))
    )

  defparsec :joltages,
    ignore(string("{"))
    |> ascii_string([?,..?,, ?0..?9], min: 1)
    |> ignore(string("}"))

  defparsec :machine,
    parsec(:lights)
    |> parsec(:buttons)
    |> parsec(:joltages)

  @doc """
  Create a machine by parsing a specification string.

  Examples
      iex> Push.Machine.from_spec("[#] (0) {1}")
      %Push.Machine{size: 1, lights: 0b1, buttons: [0b1]}
  """
  @spec from_spec(String.t()) :: __MODULE__.t()
  def from_spec(spec) do
    {:ok, tokens, _, _, _, _} = machine(spec)
    {lights, buttons, _joltages} = from_spec_tokens(tokens)
    {size, lights} = parse_lights(lights)
    buttons = Enum.map(buttons, fn b -> parse_buttons(b, size) end)
    %__MODULE__{
      size: size,
      lights: lights,
      buttons: buttons,
    }
  end

  defp from_spec_tokens([lights | tokens]) do
    from_spec_buttons(lights, [], tokens)
  end

  defp from_spec_buttons(lights, buttons, [token]) do
    {lights, Enum.reverse(buttons), token}
  end

  defp from_spec_buttons(lights, buttons, [token | tokens]) do
    from_spec_buttons(lights, [token | buttons], tokens)
  end

  @doc """
  Parse a lights string.
  """
  @spec parse_lights(String.t()) :: {integer(), integer()}
  def parse_lights(lights) do
    chars = String.to_charlist(lights)
    size = Enum.count(chars)
    lights =
      chars
      |> Enum.reverse()
      |> Enum.map(fn ch -> if ch == ?#, do: 1, else: 0 end)
      |> Enum.with_index()
      |> Enum.reduce(0, fn {bit, i}, acc -> acc + bit * (2 ** i) end)
    {size, lights}
  end

  @doc """
  Parse a buttons string.
  """
  @spec parse_buttons(String.t(), integer()) :: integer()
  def parse_buttons(buttons, size) do
    buttons
    |> String.split(",")
    |> Enum.map(&String.to_integer/1)
    |> Enum.reduce(0, fn button, acc -> acc + 2 ** (size - button - 1) end)
  end

  def state_string(state, size) do
    Integer.to_string(state, 2)
    |> String.pad_leading(size, "0")
  end
end
