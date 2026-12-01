# Projeto Final: Pipeline de Dados, Grupo 9
**Economia: dólar, Selic e inflação** · Data Science · Engenharia de Software, UniEVANGÉLICA · **Turma A**

**Pergunta-guia:** Como a Selic reagiu à inflação nos últimos 10 anos (out/2016 a set/2026), e o dólar acompanhou?

## Integrantes
| Integrante | GitHub |
|---|---|
| Kauã Gonçalves | [@KauaGoncalves27](https://github.com/KauaGoncalves27) |
| Lucas Bastos Franco | [@LucasfcBastos](https://github.com/LucasfcBastos) |
| Thiago Patrick | [@ThiagoPatrickR](https://github.com/ThiagoPatrickR) |

## Fontes (dados reais e públicos)
| Fonte | Publicador | Link |
|---|---|---|
| Dólar PTAX venda (SGS série 1) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2, de 01/10/2021 a 30/09/2026) |
| Meta Selic (SGS série 432) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.432/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2) |
| IPCA mensal e 12 meses (SIDRA tabela 1737) | IBGE | https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/63/p/201511-202609 e https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/2265/p/201610-202609 |
| Boletim Focus: IPCA esperado 12 meses | Banco Central (Olinda) | https://olinda.bcb.gov.br/olinda/servico/Expectativas/versao/v1/odata/ExpectativasMercadoInflacao12Meses |

URL exata, data da coleta e nº de registros de cada arquivo: [dados/brutos/registro_fontes.csv](dados/brutos/registro_fontes.csv).

## Executar no Google Colab

1. Abra o [notebook 01 no Colab](https://colab.research.google.com/github/KauaGoncalves27/projeto-grupo09/blob/main/notebooks/01_extracao_integracao.ipynb) e selecione **Ambiente de execução → Executar tudo** para validar as junções e gerar os dados tratados.
2. Abra o [notebook 02 no Colab](https://colab.research.google.com/github/KauaGoncalves27/projeto-grupo09/blob/main/notebooks/02_etl_sql.ipynb) e execute tudo para gerar o SQLite, ver as quatro consultas e baixar `projeto.db`.

Cada notebook baixa o repositório automaticamente em uma sessão nova do Colab. Você pode abrir o notebook 02 direto, pois os CSVs tratados já estão versionados no GitHub. O Docker é opcional.

## Executar no Jupyter local

Use Python 3.11 ou mais recente com SQLite 3.37 ou mais recente.

1. Instale as dependências na raiz do repositório com `python -m pip install -r requirements.txt`.
2. Execute todas as células de [01_extracao_integracao.ipynb](notebooks/01_extracao_integracao.ipynb). O notebook usa os JSON de `dados/brutos/` e grava os CSVs em `dados/tratados/`. Quando falta um JSON, ele tenta baixar o arquivo da API correspondente.
3. Execute todas as células de [02_etl_sql.ipynb](notebooks/02_etl_sql.ipynb). O notebook gera `dados/projeto.db` e exibe os resultados de [consultas.sql](sql/consultas.sql).

Para gerar apenas o banco a partir dos CSVs existentes, execute `python gerar_banco.py`.

## SQLite no Docker

Com o Docker Desktop em execução, use estes comandos na raiz do repositório. O `Dockerfile` instala o cliente `sqlite3` e gera um banco a partir dos CSVs durante o build. O Compose monta `dados/` para usar o banco da sua cópia local e manter o arquivo entre execuções.

```sh
docker compose build
docker compose run --rm --entrypoint python sqlite gerar_banco.py
docker compose run --rm sqlite
```

No prompt `sqlite>`, liste as tabelas com `.tables`, consulte a estrutura com `.schema base_mensal_integrada` e execute as quatro consultas com `.read sql/consultas.sql`. Para sair, use `.quit`. O cliente abre o banco em modo somente leitura.

Para executar o arquivo SQL diretamente, sem entrar no prompt:

```sh
docker compose run --rm sqlite ".read sql/consultas.sql"
```

## Estrutura
```
dados/brutos/      JSON originais das APIs + registro_fontes.csv
dados/tratados/    CSVs após limpeza e integração
dados/projeto.db   banco SQLite com cinco tabelas
notebooks/         01_extracao_integracao e 02_etl_sql
sql/               consultas.sql
gerar_banco.py     carga dos CSVs no SQLite
Dockerfile         build da imagem com o cliente SQLite e o banco
compose.yaml       geração e acesso ao banco em contêiner
figuras/           gráficos em PNG
docs/              dicionario_dados.md, diagrama_fluxo.md, resumo executivo e pitch
```

## Status
- [x] CP1: fontes e primeiro merge validado (`notebooks/01_extracao_integracao.ipynb`)
- [x] CP2: banco SQLite e consultas
- [ ] CP3: perguntas, hipóteses e painel
- [ ] Entrega final: resumo executivo e vídeo do pitch (link: _a definir_)
