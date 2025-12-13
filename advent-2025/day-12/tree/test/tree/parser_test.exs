defmodule Tree.ParserTest do
  use ExUnit.Case
  doctest Tree.Parser, import: true

  import Tree.Parser
  alias Tree.Region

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
        exp_summary: {
          [
            0,
            1,
            2,
            3,
            4,
            5,
          ],
          [
            %Region{
              grid: %Decor.Grid{size: %{x: 4, y: 4}},
              n_presents_placed: 0,
              possible_placements: [],
              remaining_n_presents: {0, 0, 0, 0, 2, 0}
            },
            %Region{
              grid: %Decor.Grid{size: %{x: 12, y: 5}},
              n_presents_placed: 0,
              possible_placements: [],
              remaining_n_presents: {1, 0, 1, 0, 2, 2}
            },
            %Region{
              grid: %Decor.Grid{size: %{x: 12, y: 5}},
              n_presents_placed: 0,
              possible_placements: [],
              remaining_n_presents: {1, 0, 1, 0, 3, 2}
            },
          ],
        },
      ]
    end

    test "parser gets expected summary", fixture do
      act_summary =
        fixture.input
        |> parse_input_string()
      assert act_summary == fixture.exp_summary
    end
  end
end
