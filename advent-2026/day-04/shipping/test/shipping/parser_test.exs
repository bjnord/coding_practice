defmodule Shipping.ParserTest do
  use ExUnit.Case
  doctest Shipping.Parser, import: true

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
        exp_descriptors: [
          {10, 3, %{0 => ?r, 1 => ?g, 2 => ?b, 3 => ?r, 4 => ?g, 5 => ?b, 6 => ?r, 7 => ?g, 8 => ?b, 9 => ?r}},
          {3, 2, %{1 => ?r, 2 => ?v}},
          {8, 3, %{0 => ?o, 3 => ?v, 7 => ?y}},
          {8, 3, %{2 => ?b, 3 => ?g, 5 => ?v}},
          {8, 1, %{2 => ?b}},
          {3, 0, %{}},
        ],
      ]
    end

    test "parser gets expected barcode desriptors", fixture do
      act_descriptors = fixture.input
                        |> parse_input_string()
      assert act_descriptors == fixture.exp_descriptors
    end
  end
end
