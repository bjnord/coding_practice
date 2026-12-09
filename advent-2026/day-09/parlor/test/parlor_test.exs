defmodule ParlorTest do
  use ExUnit.Case
  doctest Parlor

  test "greets the world" do
    assert Parlor.hello() == :world
  end
end
