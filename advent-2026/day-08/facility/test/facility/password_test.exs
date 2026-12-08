defmodule Facility.PasswordTest do
  use ExUnit.Case
  doctest Facility.Password, import: true

  alias Facility.Password

  describe "puzzle example" do
    setup do
      [
        parameters: {
          ~c"abcde",
          60,
          8,
        },
        exp_password: "dceacbed",
      ]
    end

    test "generate password from parameters", fixture do
      act_password = fixture.parameters
                     |> Password.generate()
      assert act_password == fixture.exp_password
    end
  end
end
