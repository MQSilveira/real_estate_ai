defmodule Mix.Tasks.RealEstateAi.Recommend do
  use Mix.Task

  @shortdoc "Gera recomendações de propriedades imobiliárias para um usuário."
  @moduledoc """
  Uso:
      mix real_estate_ai.recommend --user 2 --page 1 --page_size 2
  Aliases:
      -u (user), -p (page), -n (page_size)
  Também aceita --user_id e --per.
  """

  alias RealEstateAi.Recommender
  alias RealEstateAi.Data.InMemory, as: Data

  @switches [
    user: :integer,
    user_id: :integer,
    page: :integer,
    per: :integer,
    page_size: :integer
  ]
  @aliases [u: :user, p: :page, n: :page_size]

  @impl true
  def run(argv) do
    Mix.Task.run("app.start")

    {opts, _rest, _invalid} = OptionParser.parse(argv, switches: @switches, aliases: @aliases)

    user_id =
      Keyword.get(opts, :user) ||
        Keyword.get(opts, :user_id, 1)

    page = Keyword.get(opts, :page, 1)

    page_size =
      Keyword.get(opts, :per, Keyword.get(opts, :page_size, 10))

    user = Data.user(user_id)
    properties = Data.properties()

    recommendations = Recommender.recommend(user, properties, page: page, page_size: page_size)

    if recommendations == [] do
      Mix.shell().info("Nenhuma recomendação encontrada para o usuário #{user_id}.")
    else
      print_table(recommendations)
    end
  end

  defp print_table(recommendations) do
    headers = ["ID", "Cidade", "Tipo", "Preço"]

    rows =
      Enum.map(recommendations, fn prop ->
        [Integer.to_string(prop.id), prop.city, prop.type, Integer.to_string(prop.price)]
      end)

    widths = col_widths([headers | rows])
    header_line = border_line(widths)

    IO.puts(header_line)
    IO.puts(format_row(headers, widths))
    IO.puts(header_line)

    Enum.each(rows, fn row ->
      IO.puts(format_row(row, widths))
    end)

    IO.puts(header_line)
  end

  defp col_widths(rows) do
    cols = rows |> hd() |> length()

    for col <- 0..(cols - 1) do
      rows
      |> Enum.map(&(Enum.at(&1, col) |> to_string() |> String.length()))
      |> Enum.max()
    end
  end

  defp border_line(widths),
    do: "+" <> (widths |> Enum.map(&String.duplicate("-", &1 + 2)) |> Enum.join("+")) <> "+"

  defp format_row(cols, widths),
    do: format_row(cols, widths, [:right, :left, :left, :right])

  defp format_row(cols, widths, aligns) do
    cells =
      cols
      |> Enum.zip(widths)
      |> Enum.zip(aligns)
      |> Enum.map(fn {{value, width}, align} -> pad_cell(to_string(value), width, align) end)

    "| " <> Enum.join(cells, " | ") <> " |"
  end

  defp pad_cell(value, width, :left), do: String.pad_trailing(value, width)
  defp pad_cell(value, width, :right), do: String.pad_leading(value, width)
end
