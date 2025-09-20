defmodule RealEstateAi.Property do
  @moduledoc """
  Módulo para representar uma propriedade imobiliária.

  ## Examples
      iex> attrs = %{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000}
      iex> RealEstateAi.Property.new(attrs)
      {:ok, %RealEstateAi.Property{id: 1, city: "São Paulo", type: "Apartamento", price: 500_000}}

      iex> {:error, {:missing_keys, keys}} = RealEstateAi.Property.new(%{id: 1, city: "São Paulo"})
      iex> Enum.sort(keys)
      [:price, :type]

      iex> attrs = %{id: 1, city: "São Paulo", type: "Apartamento", price: -100}
      iex> RealEstateAi.Property.new(attrs)
      {:error, {:invalid_price, :non_positive, -100}}

      iex> attrs = %{id: 1, city: "São Paulo", type: "Apartamento", price: "500_000"}
      iex> RealEstateAi.Property.new(attrs)
      {:error, {:invalid_price, :not_integer, "500_000"}}

      iex> RealEstateAi.Property.new("not a map")
      {:error, :invalid_input}
  """

  @enforce_keys [:id, :city, :type, :price]
  defstruct [:id, :city, :type, :price]

  @type t :: %__MODULE__{
          id: pos_integer(),
          city: String.t(),
          type: String.t(),
          price: pos_integer()
        }

  @spec new(map()) :: {:ok, t()} | {:error, term()}
  def new(attrs) when is_map(attrs) do
    required_keys = [:id, :city, :type, :price]
    missing_keys = Enum.filter(required_keys, &(!Map.has_key?(attrs, &1)))

    if missing_keys != [] do
      {:error, {:missing_keys, missing_keys}}
    else
      do_new(attrs)
    end
  end

  def new(_), do: {:error, :invalid_input}

  defp do_new(%{id: id, city: city, type: type, price: price}) do
    with :ok <- validate_id(id),
         :ok <- validate_string(:city, city),
         :ok <- validate_string(:type, type),
         :ok <- validate_price(price) do
      {:ok, %__MODULE__{id: id, city: city, type: type, price: price}}
    end
  end

  defp validate_id(id) when is_integer(id) and id > 0, do: :ok
  defp validate_id(value), do: {:error, {:invalid_id, value}}

  defp validate_string(field, value) do
    cond do
      not is_binary(value) ->
        {:error, {:invalid_string, field, :not_string, value}}

      String.trim(value) == "" ->
        {:error, {:invalid_string, field, :empty, value}}

      true ->
        :ok
    end
  end

  defp validate_price(price) when is_integer(price) and price > 0, do: :ok

  defp validate_price(price) when not is_integer(price),
    do: {:error, {:invalid_price, :not_integer, price}}

  defp validate_price(price) when is_integer(price) and price <= 0,
    do: {:error, {:invalid_price, :non_positive, price}}
end
