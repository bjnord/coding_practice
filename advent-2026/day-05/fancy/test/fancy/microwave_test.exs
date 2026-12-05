defmodule Fancy.MicrowaveTest do
  use ExUnit.Case
  doctest Fancy.Microwave, import: true

  import Fancy.Microwave

  describe "puzzle examples" do
    setup do
      [
        inst_examples: [
          {0, {:app, 3, nil}, 3},
          {3, {:app, 3, nil}, 33},
          {33, {:app, 6, nil}, 336},
          #
          {0, {:mult, 11, nil}, 0},
          {123, {:mult, 11, nil}, 1353},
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
          #
          {26, {:bksp, nil, nil}, 2},
          {2, {:bksp, nil, nil}, 0},
          {0, {:bksp, nil, nil}, 0},
        ],
      ]
    end

    test "microwave instructions produce expected values", fixture do
      fixture.inst_examples
      |> Enum.map(fn {value, inst, exp} ->
        act = execute(value, inst)
        assert {inst, act} == {inst, exp}
      end)
    end
  end
end
