defmodule Volcano.WalkTest do
  use ExUnit.Case
  doctest Volcano.Walk, import: true

  import Volcano.Walk

  describe "puzzle example" do
    setup do
      [
        input: [
          {"A", :at, {13707, 10606}, nil},
          {"B", :offset, {-161, 17}, "A"},
          {"C", :offset, {60, -91}, "D"},
          {"E", :at, {13888, 10379}, nil},
          {"G", :offset, {0, 0}, "H"},
          {"SHOVEL", :between, "F", "C"},
          {"F", :at, {13817, 9960}, nil},
          {"D", :between, "E", "B"},
        ],
        exp_shovel_pos: {13797, 10185},
      ]
    end

    test "follow instructions to find shovel", fixture do
      act_shovel_pos = fixture.input
                       |> find_shovel()
      assert act_shovel_pos == fixture.exp_shovel_pos
    end
  end
end
