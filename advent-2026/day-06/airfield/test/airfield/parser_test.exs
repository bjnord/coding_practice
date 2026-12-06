defmodule Airfield.ParserTest do
  use ExUnit.Case
  doctest Airfield.Parser, import: true

  import Airfield.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        7-8
        6-9,8
        1-4,6
        5-7,6,2
        9-2,4
        3-1
        8-3
        """,
        exp_graph: %{
          1 => MapSet.new([3, 4, 6]),
          2 => MapSet.new([5, 9]),
          3 => MapSet.new([1, 8]),
          4 => MapSet.new([1, 9]),
          5 => MapSet.new([2, 6, 7]),
          6 => MapSet.new([1, 5, 8, 9]),
          7 => MapSet.new([5, 8]),
          8 => MapSet.new([3, 6, 7]),
          9 => MapSet.new([2, 4, 6]),
        },
      ]
    end

    test "parser gets expected node graph", fixture do
      act_graph = fixture.input
                  |> parse_input_string()
      assert act_graph == fixture.exp_graph
    end
  end
end
