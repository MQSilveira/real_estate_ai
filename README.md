# RealEstate AI

Sistema de recomendação de imóveis.

> **Stack**: Elixir `1.15+` (OTP 26 recomendado), Mix, **sem frameworks**, testes com **ExUnit** e **doctest**.  
> **Dados**: simulados **em memória** (sem banco).  
> **CLI**: `Mix.Tasks` para executar recomendações no terminal.  
> **Plus opcional**: execução via Docker.           <!-- #################$ -->

---

## O que o projeto faz

- Lê favoritos do usuário (ids de imóveis) e monta um **perfil** por par `{city, type}`.
- Recomenda **outros** imóveis com o mesmo perfil, **excluindo** os já favoritados.
- Ordena por **similaridade** de preço em relação à **mediana dos favoritos** daquele perfil (quanto mais próximo, melhor).
- **Empates**: desempata por peso do perfil (quantidade de favoritos nesse perfil) e depois por `id`.
- Remove **duplicados** por `id`.
- Retorna os resultados com **paginação**.

---

## Requisitos

- **Elixir 1.15+**  
  Recomenda-se usar **asdf** para travar versões (o projeto inclui `.tool-versions`).
- **Mix**
- **Sem banco de dados** (dados simulados via `Map/List`)

--- 

## Como rodar

```bash
# dentro do diretório do projeto
mix deps.get
mix test
mix real_estate_ai.recommend --user 1 --page 1 --page_size 2
```
<img width="565" height="374" alt="image" src="https://github.com/user-attachments/assets/011905e8-8209-44f4-950b-88d2f7b99d2c" />


## CLI — opções
--user ou --user_id: id do usuário
--page: número da página
--per ou --page_size: tamanho da página (default: 10)

Aliases: -u (user), -p (page), -n (page_size)

Exemplos:
```bash
mix real_estate_ai.recommend --user 1 --page 1 --page_size 2
mix real_estate_ai.recommend -u 1 -p 1 -n 2
```
<img width="568" height="423" alt="image" src="https://github.com/user-attachments/assets/1d146553-7a24-44f6-85ce-fffd5ccb3dfc" />



--- 

## Testes

Execute todos os testes:
```bash
mix test
```
Cobertura de cenários:
  - Usuário sem favoritos → lista vazia.
  - Usuário com favoritos → recomenda cidade + tipo e exclui favoritos.
  - Sem duplicados → não retorna propriedades repetidas.
  - Paginação → retorna a página correta após ordenar por score.

---

## Estrutura do projeto
```bash
real_estate_ai/
├── lib/
│   ├── real_estate_ai/
│   │   ├── data/
│   │   │   └── in_memory.ex        # Fonte de dados em memória
│   │   ├── property.ex             # Struct/validações da Property
│   │   └── recommender.ex          # Lógica de recomendação/score/paginação
│   └── mix/tasks/
│       └── real_estate_ai.recommend.ex   # CLI (Mix.Task)
├── test/
│   ├── real_estate_ai/
│   │   ├── property_test.exs
│   │   └── recommender_test.exs
|   ├── real_estate_ai_test.exs
│   └── test_helper.exs
├── .formatter.exs
├── .tool-versions
├── mix.exs
└── README.md
```

--- 

## Dados simulados

Propriedades: ver `RealEstateAi.Data.InMemory.properties/0` (cidades: São Paulo, Rio de Janeiro, Belo Horizonte; tipos: Apartamento/Casa).<br>
Usuários de exemplo (`RealEstateAi.Data.InMemory.user/1`):
- 1 → favoritos [1, 18]  → perfis {SP, Apartamento} e {BH, Casa}
- 2 → favoritos [7, 9]   → perfil {RJ, Apartamento}
- 3 → favoritos [16, 18] → perfil {BH, Casa}
- demais → sem favoritos

--- 

## Lógica de recomendação (resumo técnico)

- Perfil por favoritos<br>
    Para cada usuário, coletamos {city, type} dos imóveis favoritados. Um usuário pode ter vários perfis (ex.: {SP,Apto} e {BH,Casa}).

- Candidatos<br>
    Selecionamos todos os imóveis que combinam com qualquer perfil do usuário e não estão nos favoritos.

- Score de similaridade<br>
    Para cada perfil calculamos a mediana dos preços dos favoritos daquele perfil.
    O score ordena por diferença absoluta para a mediana (menor diferença = mais similar).
    Empates → perfil com mais favoritos primeiro; depois id.

- Deduplicação<br>
    Enum.uniq_by(& &1.id) garante que não haja repetidos.

- Paginação<br>
    Após ordenar, usamos page + per (também aceita page_size) para retornar o slice da lista.

---

## Esforço (estimativa)

- Iniciação do projeto (setup Mix, estrutura) — 1h
- TDD / testes automatizados (ExUnit + doctest) — 2h
- Implementação núcleo (Property, Recommender: perfil, score, paginação) — 2h
- Dados em memória (seed + helpers) — 30min
- CLI (Mix.Task) + formatação em tabela — 30min
- Validações & tratamento de erros (contratos de erro) — 1h
- Depuração & ajustes (OptionParser, flags, pequenos bugs) — 2h
- Documentação (README, exemplos de uso) — 1h
- Polimento & refatoração leve (nomenclatura, organização, mix format) — 30min

**Total Gasto: 10h e 30min** 

