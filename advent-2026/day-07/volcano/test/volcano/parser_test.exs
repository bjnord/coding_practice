defmodule Volcano.ParserTest do
  use ExUnit.Case
  doctest Volcano.Parser, import: true

  import Volcano.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        A is at 10606,13707
        B is +17,-161 from A
        C is -91,+60 from D
        E is at 10379,13888
        G is +0,-0 from H
        SHOVEL is between F and C
        F is at 9960,13817
        D is between E and B
        """,
        exp_instructions: [
          {"A", :at, {13707, 10606}, nil},
          {"B", :offset, {-161, 17}, "A"},
          {"C", :offset, {60, -91}, "D"},
          {"E", :at, {13888, 10379}, nil},
          {"G", :offset, {0, 0}, "H"},
          {"SHOVEL", :between, "F", "C"},
          {"F", :at, {13817, 9960}, nil},
          {"D", :between, "E", "B"},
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
