defmodule Arbor.ParserTest do
  use ExUnit.Case
  doctest Arbor.Parser, import: true

  import Arbor.Parser
  alias Train.Grid

  describe "puzzle example" do
    setup do
      [
        input: """
        #...#..
        .......
        ..#...#
        .......
        #...#..
        .......
        ..#...#
        """,
        exp_grid: %Grid{
          size: %{y: 7, x: 7},
          squares: %{
            {0, 0} => ?#, {0, 4} => ?#, {2, 2} => ?#, {2, 6} => ?#,
            {4, 0} => ?#, {4, 4} => ?#, {6, 2} => ?#, {6, 6} => ?#,
          },
        },
      ]
    end

    test "produces correct grid", fixture do
      act_grid = fixture.input
                 |> parse_input_string()
      assert act_grid == fixture.exp_grid
    end
  end
end
