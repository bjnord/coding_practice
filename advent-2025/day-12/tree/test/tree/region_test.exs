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
          },
          %Region{
            grid: %Decor.Grid{size: %{x: 8, y: 6}},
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
      ]
    end

    test "region grids gets expected possible present placements", fixture do
      act_possible_placements =
        fixture.regions
        |> Enum.map(fn region -> region.grid end)
        |> Enum.map(&Region.possible_placements/1)
      assert act_possible_placements == fixture.exp_possible_placements
    end
  end
end
