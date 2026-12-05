defmodule Fancy.Microwave do
  @moduledoc """
  Documentation for `Microwave`.
  """

  @type operation() :: atom()
  @type operand() :: integer()
  @type instruction() :: {operation(), operand(), operand()}
end
