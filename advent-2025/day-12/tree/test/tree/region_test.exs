defmodule Tree.RegionTest do
  use ExUnit.Case
  doctest Tree.Region, import: true

  alias Tree.Region

  describe "puzzle example" do
    setup do
      [
        regions: [
          %Region{
            grid: %Decor.Grid{size: %{x: 5, y: 5}},
            remaining_n_presents: {0, 0, 0, 0, 0, 0},
            possible_placements: %{{2, 2} => true},
          },
          %Region{
            grid: %Decor.Grid{size: %{x: 8, y: 6}},
            remaining_n_presents: {0, 0, 0, 0, 1, 0},
            possible_placements: %{},
          },
        ],
        exp_possible_placements: [
          %{
            {0, 0} => true, {0, 1} => true, {0, 2} => true,
            {1, 0} => true, {1, 1} => true, {1, 2} => true,
            {2, 0} => true, {2, 1} => true, {2, 2} => true,
          },
          %{
            {0, 0} => true, {0, 1} => true, {0, 2} => true,
            {0, 3} => true, {0, 4} => true, {0, 5} => true,
            {1, 0} => true, {1, 1} => true, {1, 2} => true,
            {1, 3} => true, {1, 4} => true, {1, 5} => true,
            {2, 0} => true, {2, 1} => true, {2, 2} => true,
            {2, 3} => true, {2, 4} => true, {2, 5} => true,
            {3, 0} => true, {3, 1} => true, {3, 2} => true,
            {3, 3} => true, {3, 4} => true, {3, 5} => true,
          }
        ],
        exp_solved: [
          true,
          false,
        ],
        exp_unsolvable: [
          false,
          true,
        ],
      ]
    end

    test "region grids get expected possible present placements", fixture do
      act_possible_placements =
        fixture.regions
        |> Enum.map(fn region -> region.grid end)
        |> Enum.map(&Region.possible_placements/1)
      assert act_possible_placements == fixture.exp_possible_placements
    end

    test "regions get expected solvable indicators", fixture do
      act_solved =
        fixture.regions
        |> Enum.map(&Region.solved?/1)
      assert act_solved == fixture.exp_solved
    end

    test "regions get expected unsolvable indicators", fixture do
      act_unsolvable =
        fixture.regions
        |> Enum.map(&Region.unsolvable?/1)
      assert act_unsolvable == fixture.exp_unsolvable
    end
  end
end
