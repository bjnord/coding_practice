defmodule RobotTest do
  use ExUnit.Case
  doctest Robot

  describe "puzzle example" do
    setup do
      [
        p1_programs: [
          "obbvb",
          "roygbv",
          "vbgyor",
          "vvvvvv",
        ],
        exp_p1_distances: [
          16,
          11,
          30,
          35,
        ],
        p2_programs: [
          "rybryb",
          "vrvbvg",
          "groovyyoyo",
          "roygbvroygbvroygbv",
        ],
        exp_p2_results: [
          {~c"rrbbyy", 32},
          {~c"rvvvbg", 33},
          {~c"rvgyyyoooo", 55},
          {~c"rrrvvvbbbgggyyyooo", 103},
        ],
      ]
    end

    test "find distances for example part 1 programs", fixture do
      act_p1_distances = fixture.p1_programs
                         |> Enum.map(&Robot.Parser.parse_input_string/1)
                         |> Enum.map(&Robot.program_distance/1)
      assert act_p1_distances == fixture.exp_p1_distances
    end


    test "find rearrangements and distances for example part 2 programs", fixture do
      sorted_programs = fixture.p2_programs
                        |> Enum.map(&Robot.Parser.parse_input_string/1)
                        |> Enum.map(&Robot.sort_program/1)
      sorted_colors = sorted_programs
                      |> Enum.map(fn program ->
                        Enum.map(program, fn {color, _} -> color end)
                      end)
      distances = sorted_programs
                  |> Enum.map(&Robot.program_distance/1)
      act_p2_results = Enum.zip(sorted_colors, distances)
      assert act_p2_results == fixture.exp_p2_results
    end
  end
end
