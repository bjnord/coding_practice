defmodule Fancy.ParserTest do
  use ExUnit.Case
  doctest Fancy.Parser, import: true

  import Fancy.Parser

  describe "puzzle example" do
    setup do
      [
        input: "[9] [*9] [/2] [1->9] [oct] [bksp]",
        exp_instructions: [
          {:app,  9, nil},
          {:mult, 9, nil},
          {:div,  2, nil},
          {:repl, 1, 9},
          {:oct,  nil, nil},
          {:bksp, nil, nil},
        ],
      ]
    end

    test "parser gets expected instructions", fixture do
      act_instructions = fixture.input
                         |> parse_input_string()
      assert act_instructions == fixture.exp_instructions
    end
  end
end
