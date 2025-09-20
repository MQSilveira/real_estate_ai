defmodule RealEstateAi.Recommender do
  @moduledoc """
  Recomendações de propriedades imobiliárias com base em favoritos do usuário.

  Regras de Recomendação:
  1. Se não houver favoritos, retorna lista vazia.
  2. Perfil do usuário:
     - cidade
     - tipo de propriedade
  3. Recomenda propriedades na mesma cidade e do mesmo tipo que os favoritos.
  4. Não recomenda propriedades já favoritados.
  5. Paginacao:
     - parâmetros: página (padrão 1), tamanho da página (padrão 10)
     - retorna apenas propriedades da página solicitada
  6. Score de Similaridade:
     - propriedades mais próximas em preço dos favoritos são recomendadas primeiro.
  """

  alias RealEstateAi.Property

  @type user :: map()
  @spec recommend(user, list(Property.t()), keyword()) :: list(Property.t())
  def recommend(user, properties, opts) when is_list(properties) do
    fav_ids = extract_favs(user)

    cond do
      fav_ids in [nil, []] ->
        []

      true ->
        fav_properties = Enum.filter(properties, &(&1.id in fav_ids))
        profiles =
          fav_properties
          |> Enum.map(&{&1.city, &1.type})
          |> Enum.uniq()

        if profiles == [] do
          []
        else
          properties
          |> Enum.filter(fn p -> {p.city, p.type} in profiles and p.id not in fav_ids end)
          |> Enum.uniq_by(& &1.id)
          |> sort_by_similarity(fav_properties)
          |> paginate(opts)
        end
    end
  end

  def recommend(_user, _properties, _opts), do: []

  defp extract_favs(%{favorites: favs}) when is_list(favs), do: favs
  defp extract_favs(%{favorite_property_ids: favs}) when is_list(favs), do: favs
  defp extract_favs(_), do: []

  defp sort_by_similarity(candidates, fav_properties) do
    groups = Enum.group_by(fav_properties, &{&1.city, &1.type})

    stats =
      for {profile, favs} <- groups, into: %{} do
        prices = Enum.map(favs, & &1.price)
        {profile, %{median: median(prices), weight: length(favs)}}
      end

    Enum.sort_by(candidates, fn p ->
      s = Map.fetch!(stats, {p.city, p.type})
      dif = abs(p.price - s.median)
      {dif, -s.weight, p.id}
    end)
  end

  defp median(list) do
    sorted = Enum.sort(list)
    len = length(sorted)
    mid = div(len, 2)

    if rem(len, 2) == 1 do
      Enum.at(sorted, mid)
    else
      div(Enum.at(sorted, mid - 1) + Enum.at(sorted, mid), 2)
    end
  end

  defp paginate(list, opts) do
    page = Keyword.get(opts, :page, 1)
    per =
      Keyword.get(opts, :per,
        Keyword.get(opts, :page_size, max(length(list), 1))
      )

    start = max((page - 1) * per, 0)
    list |> Enum.drop(start) |> Enum.take(per)
  end
end
