defmodule Facility.ParserTest do
  use ExUnit.Case
  doctest Facility.Parser, import: true

  import Facility.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        Seed: abcde
        Password start: 60
        Password length: 8
        """,
        exp_parameters: {
          ~c"abcde",
          60,
          8,
        },
      ]
    end

    test "parser gets expected facility parameters", fixture do
      act_parameters = fixture.input
                       |> parse_input_string()
      assert act_parameters == fixture.exp_parameters
    end
  end
end
