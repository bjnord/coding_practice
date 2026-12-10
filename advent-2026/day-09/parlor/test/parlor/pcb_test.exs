defmodule Parlor.PCBTest do
  use ExUnit.Case
  doctest Parlor.PCB, import: true

  import Parlor.PCB
  alias Train.Grid

  describe "puzzle example" do
    setup do
      [
        input: %Grid{
          size: %{y: 6, x: 6},
          squares: %{
            {0, 3} => ?#,
            {2, 0} => ?F, {2, 4} => ?F,
            {3, 0} => ?L, {3, 3} => ?7,
            {5, 3} => ?#,
          },
        },
        exp_grid: %Grid{
          size: %{y: 6, x: 6},
          squares: %{
            {0, 0} => ?F, {0, 1} => ?-, {0, 2} => ?7,
            {0, 3} => ?#, {0, 4} => ?F, {0, 5} => ?7,
            {1, 0} => ?L,
            {2, 0} => ?F, {2, 3} => ?J, {2, 4} => ?F,
            {3, 0} => ?L, {3, 3} => ?7,
            {4, 0} => ?F,
            {5, 0} => ?L, {5, 1} => ?-, {5, 2} => ?J,
            {5, 3} => ?#, {5, 4} => ?L, {5, 5} => ?J,
          },
        },
      ]
    end

    test "connects all deduced traces", fixture do
      act_grid = fixture.input
                 |> connect_traces()
      assert act_grid == fixture.exp_grid
    end
  end
end
