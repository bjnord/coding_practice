defmodule Inventory.ParserTest do
  use ExUnit.Case
  doctest Inventory.Parser, import: true

  import Inventory.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        57
        57
        55
        57
        76
        78
        57
        45
        43
        78
        43
        76
        43
        78
        57
        45
        57
        76
        43
        43
        76
        """,
        exp_container_ids: [
          "57", "57", "55", "57", "76", "78", "57", "45",
          "43", "78", "43", "76", "43", "78", "57", "45",
          "57", "76", "43", "43", "76",
        ],
      ]
    end

    test "parser gets expected container ID numbers", fixture do
      act_container_ids = fixture.input
                          |> parse_input_string()
      assert act_container_ids == fixture.exp_container_ids
    end
  end
end
