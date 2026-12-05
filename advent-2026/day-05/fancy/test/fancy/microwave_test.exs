defmodule Fancy.MicrowaveTest do
  use ExUnit.Case
  doctest Fancy.Microwave, import: true

  import Fancy.Microwave
  alias Fancy.Parser

  describe "puzzle examples" do
    setup do
      [
        inst_examples: [
          {0, {:app, 3, nil}, 3},
          {3, {:app, 3, nil}, 33},
          {33, {:app, 6, nil}, 336},
          {336, {:app, 9, nil}, 3369},
          {3369, {:app, 9, nil}, 3369},
          #
          {0, {:mult, 11, nil}, 0},
          {123, {:mult, 11, nil}, 1353},
          {1353, {:mult, 11, nil}, 1353},
          #
          {118, {:div, 7, nil}, 16},
          {16, {:div, 7, nil}, 2},
          {2, {:div, 7, nil}, 0},
          {0, {:div, 7, nil}, 0},
          #
          {101, {:repl, 1, 8}, 808},
          {0, {:repl, 0, 8}, 8},
          {0, {:repl, 1, 8}, 0},
          #
          {123, {:oct, nil, nil}, 173},
          {173, {:oct, nil, nil}, 255},
          {4095, {:oct, nil, nil}, 7777},
          {4096, {:oct, nil, nil}, 4096},
          #
          {26, {:bksp, nil, nil}, 2},
          {2, {:bksp, nil, nil}, 0},
          {0, {:bksp, nil, nil}, 0},
        ],
        input: "[9] [*9] [/2] [1->9] [oct] [bksp]",
        exp_reachables: [
          0,    # (no buttons pushed)
          1,    # [9][oct][bksp]
          2,    # [9][/2][/2]
          4,    # [9][/2]
          5,    # [9][oct][/2]
          8,    # [9][*9][bksp]
          9,    # [9]
          11,   # [9][oct]
          13,   # [9][oct][oct]
          36,   # [9][/2][*9]
          40,   # [9][*9][/2]
          49,   # [9][9][/2]
          81,   # [9][*9]
          89,   # [9][*9][1->9]
          99,   # [9][9]
          119,  # [9][oct][9]
          121,  # [9][*9][oct]
          143,  # [9][9][oct]
          729,  # [9][*9][*9]
          819,  # [9][*9][9]
          891,  # [9][9][*9]
          999,  # [9][9][9]
        ],
        exp_p2_reachable_sum: 35332647,
      ]
    end

    test "microwave instructions produce expected values", fixture do
      fixture.inst_examples
      |> Enum.map(fn {value, inst, exp} ->
        act = execute(value, inst)
        assert {inst, act} == {inst, exp}
      end)
    end

    test "find reachable values with max 3 button presses", fixture do
      act_reachables = fixture.input
                       |> Parser.parse_input_string()
                       |> reachables(3)
      assert act_reachables == fixture.exp_reachables
    end

    test "find reachable values with unlimited button presses", fixture do
      act_reachables = fixture.input
                       |> Parser.parse_input_string()
                       |> reachables()
                       |> Enum.sum()
      assert act_reachables == fixture.exp_p2_reachable_sum
    end
  end
end
