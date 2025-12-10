defmodule PushTest do
  use ExUnit.Case
  doctest Push

  alias Push.Machine

  describe "puzzle example" do
    setup do
      [
        machines: [
          %Machine{
            size: 4,
            lights: 0b0110,
            buttons: [
              0b0001,
              0b0101,
              0b0010,
              0b0011,
              0b1010,
              0b1100,
            ],
          },
          %Machine{
            size: 5,
            lights: 0b00010,
            buttons: [
              0b10111,
              0b00110,
              0b10001,
              0b11100,
              0b01111,
            ],
          },
          %Machine{
            size: 6,
            lights: 0b011101,
            buttons: [
              0b111110,
              0b100110,
              0b111011,
              0b011000,
            ],
          },
        ],
        exp_min_pushes: [
          2,
          3,
          2,
        ],
      ]
    end

    test "find minimum button pushes for each machine", fixture do
      act_min_pushes = fixture.machines
                       |> Enum.map(&Push.min_button_pushes/1)
      assert act_min_pushes == fixture.exp_min_pushes
    end
  end
end
