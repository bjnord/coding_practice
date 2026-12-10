defmodule Parlor.PCBTest do
  use ExUnit.Case
  doctest Parlor.PCB, import: true

  alias Parlor.Parser
  import Parlor.PCB

  describe "puzzle example" do
    setup do
      [
        # (I cheated a bit by pre-filling the LR corner to make sure
        # we get the correct dimensions when storing sparse squares)
        inputs: [
          """
          ...#..
          ......
          F...F.
          L..7..
          ......
          ...#.J
          """,
          """
          F-7
          |#|
          L-J
          """,
          """
          ..........
          .|.F..|...
          ..|....-..
          ...L.F-..J
          L...#...-.
          .....-...|
          ..7#L..|..
          |.........
          ..||..-.-.
          .........J
          """,
        ],
        exp_outputs: [
          """
          F-7#F7
          L.....
          F..JF.
          L..7..
          F.....
          L-J#LJ
          """,
          """
          F-7
          |#|
          L-J
          """,
          """
          F7F-.....7
          |||F..|L..
          ..||FJL-..
          ...LJF-..J
          L..7#L..-7
          F..JF-.F7|
          |F7#L..|||
          |||F...JLJ
          ||||..---7
          LJLJL----J
          """,
        ],
        exp_print_times: [
          290521,
          50104,
          1853455,
        ],
      ]
    end

    test "connects all deduced traces", fixture do
      exp_grids = fixture.exp_outputs
                  #|> Enum.slice(0..1)  # FIXME DEBUG TEMP
                  |> Enum.map(fn output ->
                    output
                    |> Parser.parse_input_string()
                  end)
      act_grids = fixture.inputs
                  #|> Enum.slice(0..1)  # FIXME DEBUG TEMP
                  |> Enum.map(fn input ->
                    input
                    |> Parser.parse_input_string()
                    |> connect_traces()
                    #|> tap(fn grid ->  # FIXME DEBUG TEMP
                    #  IO.puts("")
                    #  IO.puts(Grid.to_string(grid))
                    #end)
                  end)
      assert act_grids == exp_grids
    end

    test "calculates correct print times", fixture do
      act_print_times = fixture.exp_outputs
                        #|> Enum.slice(0..1)  # FIXME DEBUG TEMP
                        |> Enum.map(fn output ->
                          output
                          |> Parser.parse_input_string()
                          |> print_time()
                        end)
      assert act_print_times == fixture.exp_print_times
      #assert act_print_times == Enum.slice(fixture.exp_print_times, 0..1)  # FIXME DEBUG TEMP
    end
  end
end
