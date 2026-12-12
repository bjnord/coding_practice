defmodule Warehouse.ComputerTest do
  use ExUnit.Case
  doctest Warehouse.Computer, import: true

  import Warehouse.Computer

  describe "puzzle example" do
    setup do
      [
        input: [
          {:acc, :+, 48, :<, 460},
          {1538, :-, :acc, nil, nil},
          {2109, :-, :acc, :>, 1055},
          {:acc, :+, 513, nil, nil},
          {:acc, :+, -8, :>, 1554},
          {3937, :-, :acc, nil, nil},
          {4773, :-, :acc, :>, 2385},
          {:acc, :+, 1, :>, 2380},
          {4765, :-, :acc, :<, 2382},
          {:acc, :+, -1, :<, 2384},
          {4769, :-, :acc, :<, 2385},
          {:acc, :+, -359, nil, nil},
        ],
        exp_location: 3545,
      ]
    end

    test "run program and find location", fixture do
      act_location = fixture.input
                     |> run(2026)
      assert act_location == fixture.exp_location
    end
  end
end
