defmodule Push.ParserTest do
  use ExUnit.Case
  doctest Push.Parser, import: true

  alias Push.Machine
  import Push.Parser

  describe "puzzle example" do
    setup do
      [
        input: """
        [.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
        [...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}
        [.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}
        """,
        exp_machines: [
          %Machine{
            size: 4,
            lights: 0b0110,
            button_indexes: [
              [3],
              [1, 3],
              [2],
              [2, 3],
              [0, 2],
              [0, 1],
            ],
            buttons: [
              0b0001,
              0b0101,
              0b0010,
              0b0011,
              0b1010,
              0b1100,
            ],
            joltages: %{
              0 => 3,
              1 => 5,
              2 => 4,
              3 => 7,
            },
          },
          %Machine{
            size: 5,
            lights: 0b00010,
            button_indexes: [
              [0, 2, 3, 4],
              [2, 3],
              [0, 4],
              [0, 1, 2],
              [1, 2, 3, 4],
            ],
            buttons: [
              0b10111,
              0b00110,
              0b10001,
              0b11100,
              0b01111,
            ],
            joltages: %{
              0 => 7,
              1 => 5,
              2 => 12,
              3 => 7,
              4 => 2,
            },
          },
          %Machine{
            size: 6,
            lights: 0b011101,
            button_indexes: [
              [0, 1, 2, 3, 4],
              [0, 3, 4],
              [0, 1, 2, 4, 5],
              [1, 2],
            ],
            buttons: [
              0b111110,
              0b100110,
              0b111011,
              0b011000,
            ],
            joltages: %{
              0 => 10,
              1 => 11,
              2 => 11,
              3 => 5,
              4 => 10,
              5 => 5,
            },
          },
        ],
      ]
    end

    test "parser gets expected machines", fixture do
      act_machines = fixture.input
                     |> parse_input_string()
      assert act_machines == fixture.exp_machines
    end
  end
end
