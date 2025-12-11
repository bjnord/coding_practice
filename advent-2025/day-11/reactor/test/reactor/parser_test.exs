defmodule Reactor.ParserTest do
  use ExUnit.Case
  doctest Reactor.Parser, import: true

  import Reactor.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        aaa: you hhh
        you: bbb ccc
        bbb: ddd eee
        ccc: ddd eee fff
        ddd: ggg
        eee: out
        fff: out
        ggg: out
        hhh: ccc fff iii
        iii: out
        """,
        exp_device_graph: %{
          "aaa" => ["you", "hhh"],
          "you" => ["bbb", "ccc"],
          "bbb" => ["ddd", "eee"],
          "ccc" => ["ddd", "eee", "fff"],
          "ddd" => ["ggg"],
          "eee" => ["out"],
          "fff" => ["out"],
          "ggg" => ["out"],
          "hhh" => ["ccc", "fff", "iii"],
          "iii" => ["out"],
        },
      ]
    end

    test "parser gets expected device graph", fixture do
      act_device_graph = fixture.input
                         |> parse_input_string()
      assert act_device_graph == fixture.exp_device_graph
    end
  end
end
