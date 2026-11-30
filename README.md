# Projeto Final: Pipeline de Dados, Grupo 9
**Economia: dólar, Selic e inflação** · Data Science · Engenharia de Software, UniEVANGÉLICA · **Turma A**

**Pergunta-guia:** Como a Selic reagiu à inflação nos últimos 10 anos (out/2016 a set/2026), e o dólar acompanhou?

## Integrantes
| Integrante | GitHub |
|---|---|
| Kauã Gonçalves | [@KauaGoncalves27](https://github.com/KauaGoncalves27) |
| Lucas Bastos Franco | [@LucasfcBastos](https://github.com/LucasfcBastos) |
| _(nome a confirmar)_ | [@ThiagoPatrickR](https://github.com/ThiagoPatrickR) |

## Fontes (dados reais e públicos)
| Fonte | Publicador | Link |
|---|---|---|
| Dólar PTAX venda (SGS série 1) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2, de 01/10/2021 a 30/09/2026) |
| Meta Selic (SGS série 432) | Banco Central | https://api.bcb.gov.br/dados/serie/bcdata.sgs.432/dados?formato=json&dataInicial=01/10/2016&dataFinal=30/09/2021 (e a parte 2) |
| IPCA mensal e 12 meses (SIDRA tabela 1737) | IBGE | https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/63/p/201511-202609 e https://apisidra.ibge.gov.br/values/t/1737/n1/all/v/2265/p/201610-202609 |
| Boletim Focus: IPCA esperado 12 meses | Banco Central (Olinda) | https://olinda.bcb.gov.br/olinda/servico/Expectativas/versao/v1/odata/ExpectativasMercadoInflacao12Meses |

URL exata, data da coleta e nº de registros de cada arquivo: [dados/brutos/registro_fontes.csv](dados/brutos/registro_fontes.csv).

## Como rodar
1. `pip install -r requirements.txt` (no Google Colab as bibliotecas já vêm instaladas).
2. Abra `notebooks/01_extracao_integracao.ipynb` e execute tudo (Kernel → Restart & Run All).
   - Se `dados/brutos/` já tiver os JSON, eles são lidos de lá; senão, o notebook baixa das APIs.
   - No Colab, ao final, baixa um `.zip` com as pastas `dados/` e `docs/`.

## Estrutura
```
dados/brutos/      JSON originais das APIs + registro_fontes.csv
dados/tratados/    CSVs após limpeza e integração
notebooks/         01_extracao_integracao (CP1), 02_etl_sql, 03_eda_visualizacao
sql/               consultas.sql
figuras/           gráficos em PNG
docs/              dicionario_dados.md, diagrama_fluxo.md, resumo executivo e pitch
```

## Status
- [x] CP1: fontes e primeiro merge validado (`notebooks/01_extracao_integracao.ipynb`)
- [ ] CP2: banco SQLite e consultas
- [ ] CP3: perguntas, hipóteses e painel
- [ ] Entrega final: resumo executivo e vídeo do pitch (link: _a definir_)
