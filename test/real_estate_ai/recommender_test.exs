defmodule RealEstateAi.RecommenderTest do
  use ExUnit.Case, async: true
  alias RealEstateAi.{Property, Recommender}

  defp build(attrs), do: attrs |> Property.new() |> elem(1)

  defp properties_list() do
    [
      build(%{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000}),
      build(%{id: 2, city: "São Paulo", type: "Apartamento", price: 510_000}),
      build(%{id: 3, city: "São Paulo", type: "Apartamento", price: 540_000}),
      build(%{id: 4, city: "São Paulo", type: "Casa", price: 570_000}),
      build(%{id: 5, city: "São Paulo", type: "Casa", price: 590_000}),
      build(%{id: 6, city: "São Paulo", type: "Casa", price: 6000_000}),
      build(%{id: 7, city: "Rio de Janeiro", type: "Apartamento", price: 520_000}),
      build(%{id: 8, city: "Rio de Janeiro", type: "Apartamento", price: 530_000}),
      build(%{id: 9, city: "Rio de Janeiro", type: "Apartamento", price: 550_000}),
      build(%{id: 10, city: "Rio de Janeiro", type: "Casa", price: 580_000}),
      build(%{id: 11, city: "Rio de Janeiro", type: "Casa", price: 600_000}),
      build(%{id: 12, city: "Rio de Janeiro", type: "Casa", price: 610_000}),
      build(%{id: 13, city: "Belo Horizonte", type: "Apartamento", price: 620_000}),
      build(%{id: 14, city: "Belo Horizonte", type: "Apartamento", price: 630_000}),
      build(%{id: 15, city: "Belo Horizonte", type: "Apartamento", price: 640_000}),
      build(%{id: 16, city: "Belo Horizonte", type: "Casa", price: 650_000}),
      build(%{id: 17, city: "Belo Horizonte", type: "Casa", price: 660_000}),
      build(%{id: 18, city: "Belo Horizonte", type: "Casa", price: 670_000})
    ]
    |> Enum.map(&build/1)
  end

  defp properties_with_duplicates do
    properties_list() ++ [build(%{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000})]
  end

  test "usuário sem favoritos recebe lista vazia" do
    user = %{id: 1, favorite_property_ids: []}
    assert Recommender.recommend(user, properties_list(), page: 1, page_size: 10) == []
  end

  test "usuário com favoritos recebe lista de recomendações (mesma cidade, tipo, excluindo favoritos)" do
    user = %{id: 1, favorite_property_ids: [1, 3]}
    recommendations = Recommender.recommend(user, properties_list(), page: 1, page_size: 10)
    ids = recommendations |> Enum.map(& &1.id) |> Enum.sort()
    assert ids == Enum.sort([2])
  end

  test "propriedades duplicadas não serão recomendadas" do
    user = %{id: 1, favorite_property_ids: [1, 3]}

    recommendations =
      Recommender.recommend(user, properties_with_duplicates(), page: 1, page_size: 10)

    ids = recommendations |> Enum.map(& &1.id) |> Enum.sort()
    assert length(ids) == recommendations |> Enum.uniq_by(& &1.id) |> length()
  end

  test "página fora do intervalo retorna lista vazia" do
    user = %{id: 1, favorite_property_ids: [1]}
    recommendations = Recommender.recommend(user, properties_list(), page: 100, page_size: 10)
    assert recommendations == []
  end

  test "paginacao funciona corretamente" do
    user = %{id: 1, favorite_property_ids: [1]}
    recommendations_page_1 = Recommender.recommend(user, properties_list(), page: 1, page_size: 1)
    recommendations_page_2 = Recommender.recommend(user, properties_list(), page: 2, page_size: 1)
    assert length(recommendations_page_1) == 1
    assert length(recommendations_page_2) == 1
    assert recommendations_page_1 != recommendations_page_2
  end
end
