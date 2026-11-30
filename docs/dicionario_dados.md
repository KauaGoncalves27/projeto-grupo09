# Dicionário de dados: `base_mensal_integrada`

Tabela final da integração (notebook 01). **120 linhas** (1 por mês, 2016-10 a 2026-09), **15 colunas**, 0 ausentes.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `mes` | object | BCB/SGS (data) | Mês de referência, AAAA-MM. Chave da tabela |
| `ano` | int64 | derivada de mes | Ano do mês de referência |
| `dolar_medio_rs` | float64 | BCB/SGS série 1 | Média do dólar PTAX venda nos dias úteis do mês, R$ por US$ |
| `dolar_fim_rs` | float64 | BCB/SGS série 1 | Dólar PTAX venda no último dia útil do mês, R$ por US$ |
| `dias_uteis` | int64 | BCB/SGS série 1 | Nº de dias com cotação no mês |
| `dias_atipicos` | int64 | derivada (série 1) | Nº de dias do mês marcados como atípicos (patamar fora de 1,5 x IQR ou variação diária com |z| > 4) |
| `selic_fim_aa` | float64 | BCB/SGS série 432 | Meta Selic vigente no último dia do mês, % ao ano |
| `mudancas_selic` | int64 | derivada (série 432) | Nº de mudanças da meta Selic que entraram em vigor no mês (feriado -> próximo dia útil) |
| `mudanca_selic_mes_pp` | float64 | derivada (série 432) | Soma das mudanças da Selic no mês, pontos percentuais (+ alta, - corte) |
| `ipca_mensal_pct` | float64 | IBGE/SIDRA 1737, var. 63 | IPCA, variação no mês, % |
| `ipca_12m_pct` | float64 | IBGE/SIDRA 1737, var. 2265 | IPCA acumulado em 12 meses, % (inflação realizada) |
| `focus_ipca12m_esperado_pct` | float64 | BCB/Olinda, Focus | Média mensal da mediana do IPCA esperado para os próximos 12 meses, % (não suavizada, base 0) |
| `juro_real_expost_pp` | float64 | derivada | selic_fim_aa - ipca_12m_pct, pontos percentuais (juro real com a inflação passada) |
| `juro_real_exante_pp` | float64 | derivada | selic_fim_aa - focus_ipca12m_esperado_pct, pontos percentuais (juro real com a inflação esperada) |
| `focus_boletins_mes` | int64 | BCB/Olinda, Focus | Nº de boletins diários do Focus usados na média do mês |
