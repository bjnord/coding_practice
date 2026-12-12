defmodule Airfield.LightingTest do
  use ExUnit.Case
  doctest Airfield.Lighting, import: true

  import Airfield.Lighting

  describe "examples" do
    setup do
      [
        input_3x3: %{
          1 => MapSet.new([3, 4, 6]),
          2 => MapSet.new([5, 9]),
          3 => MapSet.new([1, 8]),
          4 => MapSet.new([1, 9]),
          5 => MapSet.new([2, 6, 7]),
          6 => MapSet.new([1, 5, 8, 9]),
          7 => MapSet.new([5, 8]),
          8 => MapSet.new([3, 6, 7]),
          9 => MapSet.new([2, 4, 6]),
        },
        exp_grid_3x3: [
          [2, 5, 7],
          [9, 6, 8],
          [4, 1, 3],
        ],
        exp_center_3x3: 6,
        coordinates_3x3: [
          {20, 11},  # light ID 1
          {22, 10},  # light ID 2
          {20, 12},  # light ID 3
        ],
        exp_translation_3x3: {true, false, {20, 10}},
        exp_position_3x3: {22, 12},
        input_5x5: %{
          1  => MapSet.new([2, 6]),
          2  => MapSet.new([1, 3, 7]),
          3  => MapSet.new([2, 4, 8]),
          4  => MapSet.new([3, 5, 9]),
          5  => MapSet.new([4, 10]),
          6  => MapSet.new([1, 7, 11]),
          7  => MapSet.new([2, 6, 8, 12]),
          8  => MapSet.new([3, 7, 9, 13]),
          9  => MapSet.new([4, 8, 10, 14]),
          10 => MapSet.new([5, 9, 15]),
          11 => MapSet.new([6, 12, 16]),
          12 => MapSet.new([7, 11, 13, 17]),
          13 => MapSet.new([8, 12, 14, 18]),
          14 => MapSet.new([9, 13, 15, 19]),
          15 => MapSet.new([10, 14, 20]),
          16 => MapSet.new([11, 17, 21]),
          17 => MapSet.new([12, 16, 18, 22]),
          18 => MapSet.new([13, 17, 19, 23]),
          19 => MapSet.new([14, 18, 20, 24]),
          20 => MapSet.new([15, 19, 25]),
          21 => MapSet.new([16, 22]),
          22 => MapSet.new([17, 21, 23]),
          23 => MapSet.new([18, 22, 24]),
          24 => MapSet.new([19, 23, 25]),
          25 => MapSet.new([20, 24]),
        },
        exp_grid_5x5: [
          [ 1,  2,  3,  4,  5],
          [ 6,  7,  8,  9, 10],
          [11, 12, 13, 14, 15],
          [16, 17, 18, 19, 20],
          [21, 22, 23, 24, 25],
        ],
        exp_center_5x5: 13,
      ]
    end

    # NOTE this test might be fragile; algorithm can start from any corner
    test "construct node grid from node graph (3x3 example)", fixture do
      act_grid_3x3 = fixture.input_3x3
                     |> node_grid()
                     |> grid_to_matrix()
      assert act_grid_3x3 == fixture.exp_grid_3x3
    end

    test "find center node ID of node grid (3x3 example)", fixture do
      act_center_3x3 = fixture.input_3x3
                       |> node_grid()
                       |> center_node_id()
      assert act_center_3x3 == fixture.exp_center_3x3
    end

    test "find translation of node grid (3x3 example)", fixture do
      act_translation_3x3 = fixture.input_3x3
                            |> node_grid()
                            |> find_translation(fixture.coordinates_3x3)
      assert act_translation_3x3 == fixture.exp_translation_3x3
    end

    test "find location of light ID 7 (3x3 example)", fixture do
      lit = node_grid(fixture.input_3x3)
      act_position_3x3 = lit
                         |> find_translation(fixture.coordinates_3x3)
                         |> then(&(translated_position_of(lit, 7, &1)))
      assert act_position_3x3 == fixture.exp_position_3x3
    end

    # NOTE this test might be fragile; algorithm can start from any corner
    test "construct node grid from node graph (5x5 example)", fixture do
      act_grid_5x5 = fixture.input_5x5
                     |> node_grid()
                     |> grid_to_matrix()
      assert act_grid_5x5 == fixture.exp_grid_5x5
    end

    test "find center node ID of node grid (5x5 example)", fixture do
      act_center_5x5 = fixture.input_5x5
                       |> node_grid()
                       |> center_node_id()
      assert act_center_5x5 == fixture.exp_center_5x5
    end
  end
end
