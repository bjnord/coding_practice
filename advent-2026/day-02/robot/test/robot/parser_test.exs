defmodule Robot.ParserTest do
  use ExUnit.Case
  doctest Robot.Parser, import: true

  import Robot.Parser

  describe "puzzle example" do
    setup do
      [
        input: "obbvb",
        exp_waypoints: [
          {?o, 1}, 
          {?b, 4}, 
          {?b, 4}, 
          {?v, 5}, 
          {?b, 4}, 
        ],
      ]
    end

    test "parser gets expected waypoints", fixture do
      act_waypoints = fixture.input
                      |> parse_input_string()
      assert act_waypoints == fixture.exp_waypoints
    end
  end
end
