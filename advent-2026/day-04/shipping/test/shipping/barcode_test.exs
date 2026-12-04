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
      ]
    end

    test "generate barcode printer instructions", fixture do
      act_instructions = fixture.input
                         |> parse_input_string()
                         |> Enum.map(&instruction/1)
      assert act_instructions == fixture.exp_instructions
    end
  end
end
