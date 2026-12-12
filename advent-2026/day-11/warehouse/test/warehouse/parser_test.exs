defmodule Warehouse.ParserTest do
  use ExUnit.Case
  doctest Warehouse.Parser, import: true

  import Warehouse.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        acc = acc + 48 if acc < 460
        acc = 1538 - acc
        acc = 2109 - acc if acc > 1055
        acc = acc + 513
        acc = acc + -8 if acc > 1554
        acc = 3937 - acc
        acc = 4773 - acc if acc > 2385
        acc = acc + 1 if acc > 2380
        acc = 4765 - acc if acc < 2382
        acc = acc + -1 if acc < 2384
        acc = 4769 - acc if acc < 2385
        acc = acc + -359
        """,
        exp_instructions: [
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
      ]
    end

    test "parser gets expected instructions", fixture do
      act_instructions = fixture.input
                         |> parse_input_string()
      assert act_instructions == fixture.exp_instructions
    end
  end
end
