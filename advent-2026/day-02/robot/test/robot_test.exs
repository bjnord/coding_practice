defmodule RobotTest do
  use ExUnit.Case
  doctest Robot

  describe "puzzle example" do
    setup do
      [
        programs: [
          "obbvb",
          "roygbv",
          "vbgyor",
          "vvvvvv",
        ],
        exp_distances: [
          16,
          11,
          30,
          35,
        ],
      ]
    end

    test "find distances for example programs", fixture do
      act_distances = fixture.programs
                      |> Enum.map(&Robot.Parser.parse_input_string/1)
                      |> Enum.map(&Robot.program_distance/1)
      assert act_distances == fixture.exp_distances
    end
  end
end
