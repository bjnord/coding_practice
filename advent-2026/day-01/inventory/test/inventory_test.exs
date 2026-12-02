defmodule InventoryTest do
  use ExUnit.Case
  doctest Inventory

  describe "puzzle example" do
    setup do
      [
        container_ids: [
          "57", "57", "55", "57", "76", "78", "57", "45",
          "43", "78", "43", "76", "43", "78", "57", "45",
          "57", "76", "43", "43", "76",
        ],
        exp_top_3_ids: [
          "76", "57", "43",
        ],
        exp_bottom_3_ids: [
          "78", "55", "45",
        ],
      ]
    end

    test "finds expected top-3 container ID numbers", fixture do
      act_top_3_ids = fixture.container_ids
                      |> Inventory.top_3()
                      |> Enum.sort(:desc)
      assert act_top_3_ids == fixture.exp_top_3_ids
    end

    test "finds expected bottom-3 container ID numbers", fixture do
      act_bottom_3_ids = fixture.container_ids
                         |> Inventory.bottom_3()
                         |> Enum.sort(:desc)
      assert act_bottom_3_ids == fixture.exp_bottom_3_ids
    end
  end
end
