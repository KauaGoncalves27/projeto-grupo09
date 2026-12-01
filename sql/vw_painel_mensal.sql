-- VIEW final do Grupo 9: a tabela pronta para a EDA (notebook 03).
-- É criada por gerar_banco.py logo depois da carga das tabelas.
--
-- Parte de base_mensal_integrada (120 meses) e acrescenta, dentro do banco:
--   * a volatilidade do dólar no mês, vinda da base diária (CTE + LEFT JOIN);
--   * variações no tempo com funções de janela (LAG);
--   * a expectativa do Focus feita 12 meses antes, para medir o erro da previsão;
--   * categorias com CASE WHEN (decisão do Copom, faixa da Selic e do juro real).
-- Os primeiros meses ficam com NULL nas colunas com LAG, porque não existe mês
-- anterior dentro do período (1 mês para a variação mensal, 12 para as de 12 meses).
CREATE VIEW vw_painel_mensal AS
WITH volatilidade AS (
    SELECT strftime('%Y-%m', data) AS mes,
           AVG(ABS(var_dolar_pct)) AS dolar_var_abs_media_pct
    FROM base_diaria_dolar_selic
    GROUP BY strftime('%Y-%m', data)
)
SELECT b.mes,
       b.ano,
       CAST(SUBSTR(b.mes, 6, 2) AS INTEGER) AS mes_num,
       b.dolar_medio_rs,
       b.dolar_fim_rs,
       100.0 * (b.dolar_fim_rs / LAG(b.dolar_fim_rs) OVER w - 1) AS dolar_var_mes_pct,
       100.0 * (b.dolar_medio_rs / LAG(b.dolar_medio_rs, 12) OVER w - 1) AS dolar_var_12m_pct,
       v.dolar_var_abs_media_pct,
       b.dias_uteis,
       b.dias_atipicos,
       b.selic_fim_aa,
       CASE
           WHEN b.selic_fim_aa < 7 THEN 'Baixa (< 7%)'
           WHEN b.selic_fim_aa < 11 THEN 'Moderada (7% a < 11%)'
           ELSE 'Alta (≥ 11%)'
       END AS faixa_selic,
       b.mudancas_selic,
       b.mudanca_selic_mes_pp,
       CASE
           WHEN b.mudanca_selic_mes_pp > 0 THEN 'alta'
           WHEN b.mudanca_selic_mes_pp < 0 THEN 'corte'
           ELSE 'manutenção'
       END AS decisao_selic,
       b.selic_fim_aa - LAG(b.selic_fim_aa, 12) OVER w AS selic_var_12m_pp,
       b.ipca_mensal_pct,
       b.ipca_12m_pct,
       b.focus_ipca12m_esperado_pct,
       LAG(b.focus_ipca12m_esperado_pct, 12) OVER w AS focus_feito_12m_antes_pct,
       b.ipca_12m_pct - LAG(b.focus_ipca12m_esperado_pct, 12) OVER w AS erro_focus_pp,
       b.juro_real_expost_pp,
       b.juro_real_exante_pp,
       CASE
           WHEN b.juro_real_exante_pp < 0 THEN 'negativo (< 0)'
           WHEN b.juro_real_exante_pp < 4 THEN 'moderado (0 a < 4 p.p.)'
           ELSE 'alto (≥ 4 p.p.)'
       END AS faixa_juro_real
FROM base_mensal_integrada AS b
LEFT JOIN volatilidade AS v ON v.mes = b.mes
WINDOW w AS (ORDER BY b.mes);
