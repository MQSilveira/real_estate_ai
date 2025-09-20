defmodule RealEstateAi.Data.InMemory do
  @moduledoc """
  Fonte de dados "in-memory" para propriedades imobiliárias.
  """

  alias RealEstateAi.Property

  @type user :: %{id: pos_integer(), name: String.t(), favorite_property_ids: [pos_integer()]}

  @doc "Propriedades de exemplo convertidas para `%Property{}`."
  @spec properties() :: [Property.t()]
  def properties do
    [
      %{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000},
      %{id: 2, city: "São Paulo", type: "Apartamento", price: 510_000},
      %{id: 3, city: "São Paulo", type: "Apartamento", price: 540_000},
      %{id: 4, city: "São Paulo", type: "Casa", price: 570_000},
      %{id: 5, city: "São Paulo", type: "Casa", price: 590_000},
      %{id: 6, city: "São Paulo", type: "Casa", price: 600_000},
      %{id: 7, city: "Rio de Janeiro", type: "Apartamento", price: 520_000},
      %{id: 8, city: "Rio de Janeiro", type: "Apartamento", price: 530_000},
      %{id: 9, city: "Rio de Janeiro", type: "Apartamento", price: 550_000},
      %{id: 10, city: "Rio de Janeiro", type: "Casa", price: 580_000},
      %{id: 11, city: "Rio de Janeiro", type: "Casa", price: 600_000},
      %{id: 12, city: "Rio de Janeiro", type: "Casa", price: 610_000},
      %{id: 13, city: "Belo Horizonte", type: "Apartamento", price: 620_000},
      %{id: 14, city: "Belo Horizonte", type: "Apartamento", price: 630_000},
      %{id: 15, city: "Belo Horizonte", type: "Apartamento", price: 640_000},
      %{id: 16, city: "Belo Horizonte", type: "Casa", price: 650_000},
      %{id: 17, city: "Belo Horizonte", type: "Casa", price: 660_000},
      %{id: 18, city: "Belo Horizonte", type: "Casa", price: 670_000}
    ]
    |> Enum.map(&build!/1)
  end

  @doc "Usuários de exemplo."
  @spec user(pos_integer()) :: user()
  def user(1), do: %{id: 1, name: "Alice", favorite_property_ids: [1, 18]}
  def user(2), do: %{id: 2, name: "Marios", favorite_property_ids: [7, 9]}
  def user(3), do: %{id: 3, name: "Ana", favorite_property_ids: [16, 18]}
  def user(_), do: %{id: 0, name: "Guest", favorite_property_ids: []}

  defp build!(atts) do
    case Property.new(atts) do
      {:ok, prop} -> prop
      {:error, reason} -> raise ArgumentError, "Erro ao construir propriedade: #{inspect(reason)}"
    end
  end
end
