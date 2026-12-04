defmodule Shipping.BarcodeTest do
  use ExUnit.Case
  doctest Shipping.Barcode, import: true

  import Shipping.Barcode
  import Shipping.Parser

  describe "puzzle examples" do
    setup do
      [
        input: """
        rgbrgbrgbr
        ?rv
        o??v???y
        ??bg?v??
        ??b?????
        ???
        """,
        exp_instructions: [
          ~c"rgb",
          ~c"vr",
          ~c"oryvr",
          ~c"rvbg",
          ~c"b",
          ~c"r",
        ],
        input2: """
        rro??
        ?g
        ?g???
        ??r?????
        ??g?
        ??
        yy?v?o
        ???v
        b?g??
        ?y??v?or
        ????r?o
        ??
        ?????
        ?r??v?r
        """,
        exp_big_instruction: ~c"rrovbrgogryyrvro",
      ]
    end

    test "generate barcode printer instructions (part 1)", fixture do
      act_instructions = fixture.input
                         |> parse_input_string()
                         |> Enum.map(&instruction/1)
      assert act_instructions == fixture.exp_instructions
    end

    test "generate big barcode printer instruction (part 2)", fixture do
      act_instruction = fixture.input2
                        |> String.replace("\n", "")
                        |> parse_input_string()
                        |> Enum.at(0)
                        |> then(&(instruction(&1)))
      assert act_instruction == fixture.exp_big_instruction
    end
  end
end
