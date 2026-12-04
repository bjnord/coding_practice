defmodule Arbor.ForestTest do
  use ExUnit.Case
  doctest Arbor.Forest, import: true

  describe "puzzle example" do
    setup do
      [
        inputs: [
          """
          #...#
          .....
          .....
          .....
          #...#
          """,
          """
          .#..#
          .....
          .....
          .#..#
          .....
          """,
          """
          .....
          .....
          .##..
          .##..
          .....
          """,
          """
          #.###
          .##.#
          ##.##
          .#.#.
          .##.#
          """,
          """
          #..#
          .##.
          .##.
          #..#
          """,
          """
          #...#
          .....
          ..#.#
          .....
          #.#.#
          """,
          """
          #...#..
          .......
          ..#...#
          .......
          #...#..
          .......
          ..#...#
          """,
          """
          .##..
          .##.#
          .....
          #.##.
          ..##.
          """,
          """
          #.#.#
          .....
          #.#.#
          .....
          #.#.#
          """,
          """
          #####
          #####
          #####
          #####
          #####
          """,
        ],
        exp_n_squares: [
          1, 1, 1, 1,
          2, 2, 2, 2,
          5,
          30,
        ],
        rot_inputs: [
          """
          #...#
          .....
          .....
          .....
          #...#
          """,
          """
          .#...
          ....#
          .....
          #....
          ...#.
          """,
          """
          ..#..
          .....
          #...#
          .....
          ..#..
          """,
          """
          ....#..
          .......
          #......
          .......
          ......#
          .......
          ..#....
          """,
          """
          #..#..#
          .......
          .......
          #..#..#
          .......
          .......
          #..#..#
          """,
          """
          ..#....
          ....#..
          .#....#
          ...#...
          #....#.
          ..#....
          ....#..
          """,
          """
          #.###
          .##.#
          ##.##
          .#.#.
          .##.#
          """,
          """
          #######
          #######
          #######
          #######
          #######
          #######
          #######
          """,
          ],
        exp_n_rot_squares: [
          1, 1, 1, 1,
          6, 6,
          5,
          196,
        ],
      ]
    end

    test "produces correct square counts", fixture do
      act_n_squares = fixture.inputs
                      |> Enum.map(&Arbor.Parser.parse_input_string/1)
                      |> Enum.map(&Arbor.Forest.n_squares/1)
      assert act_n_squares == fixture.exp_n_squares
    end

    test "produces correct rotated square counts", fixture do
      act_n_rot_squares = fixture.rot_inputs
                          |> Enum.map(&Arbor.Parser.parse_input_string/1)
                          |> Enum.map(&Arbor.Forest.n_rot_squares/1)
      assert act_n_rot_squares == fixture.exp_n_rot_squares
    end
  end
end
