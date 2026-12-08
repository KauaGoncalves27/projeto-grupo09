# Projeto Final: Pipeline de Dados, Grupo 9
**Economia: dólar, Selic e inflação** · Data Science · Engenharia de Software, UniEVANGÉLICA · **Turma A**

**Pergunta-guia:** Como a Selic reagiu à inflação nos últimos 10 anos (out/2016 a set/2026), e o dólar acompanhou?

## Integrantes
| Integrante | GitHub |
|---|---|
| Kauã Gonçalves | [@KauaGoncalves27](https://github.com/KauaGoncalves27) |
| Lucas Bastos Franco | [@LucasfcBastos](https://github.com/LucasfcBastos) |
| Thiago Patrick | [@ThiagoPatrickR](https://github.com/ThiagoPatrickR) |
| Paula Alves Porto | [@Pport0](https://github.com/Pport0) |
| Camilly Christine Sacch Floriano | [@CamillyFloriano](https://github.com/CamillyFloriano) |

## Fontes (dados reais e públicos)
| Fonte | Publicador | Link |
|---|---|---|
| Dólar PTAX venda (SGS série 1) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2, de 01/10/2021 a 30/09/2026) |
| Meta Selic (SGS série 432) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.432/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2) |
| IPCA mensal e 12 meses (SIDRA tabela 1737) | IBGE | https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/63/p/201511-202609 e https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/2265/p/201610-202609 |
| Boletim Focus: IPCA esperado 12 meses | Banco Central (Olinda) | https://olinda.bcb.gov.br/olinda/servico/Expectativas/versao/v1/odata/ExpectativasMercadoInflacao12Meses |

URL exata, data da coleta e nº de registros de cada arquivo: [dados/brutos/registro_fontes.csv](dados/brutos/registro_fontes.csv).

## Vídeo do pitch

🎥 **[Assista ao pitch no YouTube](https://youtu.be/ejFl7NNGy7E)** (5–7 min).
Backup: **[pasta no Google Drive](https://drive.google.com/drive/folders/16kng3n8cAjagGtXChEJm8AKyLI6e3m5v?usp=sharing)**.

Entrega final: [resumo executivo (PDF)](docs/resumo_executivo.pdf) · [slides do pitch (PDF)](docs/pitch_slides.pdf) · [slides do pitch (PPTX)](docs/pitch_slides.pptx).

## Executar no Google Colab

1. Abra o [notebook 01 no Colab](https://colab.research.google.com/github/KauaGoncalves27/projeto-grupo09/blob/main/notebooks/01_extracao_integracao.ipynb) e selecione **Ambiente de execução → Executar tudo** para validar as junções e gerar os dados tratados.
2. Abra o [notebook 02 no Colab](https://colab.research.google.com/github/KauaGoncalves27/projeto-grupo09/blob/main/notebooks/02_etl_sql.ipynb) e execute tudo para gerar o SQLite com a VIEW final, ver as doze consultas e baixar `projeto.db`.
3. Abra o [notebook 03 no Colab](https://colab.research.google.com/github/KauaGoncalves27/projeto-grupo09/blob/main/notebooks/03_eda_visualizacao.ipynb) e execute tudo para ver as hipóteses, a análise exploratória e o rascunho do painel. No fim, ele baixa os gráficos em um ZIP.

Cada notebook baixa o repositório automaticamente em uma sessão nova do Colab. Você pode abrir os notebooks 02 e 03 direto, pois os CSVs tratados já estão versionados no GitHub.

## Executar no Jupyter local

Use Python 3.11 ou mais recente com SQLite 3.37 ou mais recente.

1. Instale as dependências na raiz do repositório com `python -m pip install -r requirements.txt`.
2. Execute todas as células de [01_extracao_integracao.ipynb](notebooks/01_extracao_integracao.ipynb). O notebook usa os JSON de `dados/brutos/` e grava os CSVs em `dados/tratados/`. Quando falta um JSON, ele tenta baixar o arquivo da API correspondente.
3. Execute todas as células de [02_etl_sql.ipynb](notebooks/02_etl_sql.ipynb). O notebook gera `dados/projeto.db`, cria a VIEW [vw_painel_mensal](sql/vw_painel_mensal.sql), exibe os resultados de [consultas.sql](sql/consultas.sql) e confere dois resultados com Pandas.
4. Execute todas as células de [03_eda_visualizacao.ipynb](notebooks/03_eda_visualizacao.ipynb). O notebook lê a VIEW, testa as cinco hipóteses e grava os gráficos em `figuras/`.

Para gerar apenas o banco a partir dos CSVs existentes, execute `python gerar_banco.py`.

## Estrutura
```
dados/brutos/      JSON originais das APIs + registro_fontes.csv
dados/tratados/    CSVs após limpeza e integração
dados/projeto.db   banco SQLite com cinco tabelas e a VIEW vw_painel_mensal
notebooks/         01_extracao_integracao, 02_etl_sql e 03_eda_visualizacao
sql/               consultas.sql (12 consultas) e vw_painel_mensal.sql (VIEW final)
gerar_banco.py     carga dos CSVs e criação da VIEW no SQLite
figuras/           gráficos em PNG (inclui 08_antes_e_depois.png)
docs/              dicionario_dados.md, diagrama_fluxo.md, resumo_executivo.pdf, pitch_slides.pdf e pitch_slides.pptx
```

## Status
- [x] CP1: fontes e primeiro merge validado (`notebooks/01_extracao_integracao.ipynb`)
- [x] CP2: banco SQLite e consultas (`notebooks/02_etl_sql.ipynb`, `sql/`)
- [x] CP3: perguntas, hipóteses e painel final (`notebooks/03_eda_visualizacao.ipynb`, gráficos em `figuras/`)
- [x] Entrega final: [resumo executivo](docs/resumo_executivo.pdf) e [slides do pitch](docs/pitch_slides.pdf) prontos
- [x] Vídeo do pitch: [YouTube](https://youtu.be/ejFl7NNGy7E) (backup no [Google Drive](https://drive.google.com/drive/folders/16kng3n8cAjagGtXChEJm8AKyLI6e3m5v?usp=sharing)) — lembrar de enviar o link também no AVA
