defmodule RealEstateAi.PropertyTest do
  use ExUnit.Case, async: true
  doctest RealEstateAi.Property
  alias RealEstateAi.Property

  describe "new/1" do
    test "constrói uma property de um map válido" do
      attrs = %{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000}
      assert {:ok, %Property{} = prop} = Property.new(attrs)
      assert prop.id == 1
      assert prop.city == "São Paulo"
      assert prop.type == "Apartamento"
      assert prop.price == 500_000
    end

    test "retorna erro quando o map está faltando chaves obrigatórias" do
      assert {:error, {:missing_keys, keys}} = Property.new(%{id: 1, city: "São Paulo"})
      assert Enum.sort(keys) == [:price, :type]
    end

    test "retorna erro quando price não é um inteiro positivo" do
      assert {:error, {:invalid_price, :non_positive, -100}} =
               Property.new(%{id: 1, city: "São Paulo", type: "Apartamento", price: -100})

      assert {:error, {:invalid_price, :not_integer, "500000"}} =
               Property.new(%{id: 1, city: "São Paulo", type: "Apartamento", price: "500000"})
    end

    test "retorna erro quando price for 0 ou negativo" do
      assert {:error, {:invalid_price, :non_positive, 0}} =
               Property.new(%{id: 1, city: "São Paulo", type: "Apartamento", price: 0})
    end

    test "retorna erro quando o input não é um map" do
      assert {:error, :invalid_input} = Property.new("not a map")
      assert {:error, :invalid_input} = Property.new(123)
      assert {:error, :invalid_input} = Property.new(nil)
    end
  end
end
