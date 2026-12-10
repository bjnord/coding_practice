defmodule Parlor.ParserTest do
  use ExUnit.Case
  doctest Parlor.Parser, import: true

  import Parlor.Parser
  alias Train.Grid

  describe "puzzle example" do
    setup do
      [
        # (I cheated a bit by pre-filling the LR corner to make sure
        # we get the correct dimensions when storing sparse squares)
        input: """
        ...#..
        ......
        F...F.
        L..7..
        ......
        ...#.J
        """,
        exp_grid: %Grid{
          size: %{y: 6, x: 6},
          squares: %{
            {0, 3} => ?#,
            {2, 0} => ?F, {2, 4} => ?F,
            {3, 0} => ?L, {3, 3} => ?7,
            {5, 3} => ?#, {5, 5} => ?J,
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
