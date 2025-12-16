defmodule TreeTest do
  use ExUnit.Case
  doctest Tree

  alias Tree.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        0:
        ###
        ##.
        ##.

        1:
        ###
        ##.
        .##

        2:
        .##
        ###
        ##.

        3:
        ##.
        ###
        ##.

        4:
        ###
        #..
        ###

        5:
        ###
        .#.
        ###

        4x4: 0 0 0 0 2 0
        12x5: 1 0 1 0 2 2
        12x5: 1 0 1 0 3 2
        """,
        exp_answers: [
          true,
          true,
          false
        ],
      ]
    end

    test "regions get expected present placement answers", fixture do
      act_answers =
        fixture.input
        |> Parser.parse_input_string()
        |> Enum.map(&Tree.can_fit_presents?/1)
      assert act_answers == fixture.exp_answers
    end
  end
end
