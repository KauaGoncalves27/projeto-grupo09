-- 1. Qual é a cobertura mensal da base integrada?
SELECT COUNT(*) AS meses,
       MIN(mes) AS primeiro_mes,
       MAX(mes) AS ultimo_mes,
       SUM(dias_uteis) AS dias_com_cotacao
FROM base_mensal_integrada;

-- 2. Quais foram as médias anuais dos indicadores nos meses disponíveis?
-- A coluna meses_disponiveis identifica os anos com cobertura parcial.
SELECT ano,
       COUNT(*) AS meses_disponiveis,
       ROUND(AVG(dolar_medio_rs), 4) AS dolar_medio_rs,
       ROUND(AVG(selic_fim_aa), 2) AS selic_media_aa,
       ROUND(AVG(ipca_12m_pct), 2) AS ipca_12m_medio_pct
FROM base_mensal_integrada
GROUP BY ano
ORDER BY ano;

-- 3. Como câmbio, Selic, IPCA realizado e expectativa Focus se comparam por mês?
-- JOIN de três tabelas. O dólar é agregado por mês e a Selic vem do último
-- dia útil registrado na base diária. Exibe os 12 meses mais recentes.
WITH diaria_por_mes AS (
    SELECT SUBSTR(data, 1, 7) AS mes,
           AVG(dolar_rs) AS dolar_medio_rs,
           MAX(data) AS ultimo_dia_util
    FROM base_diaria_dolar_selic
    GROUP BY SUBSTR(data, 1, 7)
)
SELECT d.mes,
       ROUND(d.dolar_medio_rs, 4) AS dolar_medio_rs,
       (SELECT selic_meta_aa
        FROM base_diaria_dolar_selic
        WHERE data = d.ultimo_dia_util) AS selic_ultimo_dia_util_aa,
       i.ipca_12m_pct,
       f.focus_ipca12m_esperado_pct,
       ROUND(i.ipca_12m_pct - f.focus_ipca12m_esperado_pct, 2) AS diferenca_pp
FROM diaria_por_mes AS d
JOIN ipca_ibge_mensal AS i ON i.mes = d.mes
JOIN focus_ipca12m_mensal AS f ON f.mes = d.mes
ORDER BY d.mes DESC
LIMIT 12;

-- 4. Há meses sem par, chaves duplicadas ou variações diárias ausentes?
-- Um nulo na primeira cotação é esperado porque ela não tem dia anterior.
SELECT 'meses sem IPCA ou Focus' AS verificacao, COUNT(*) AS ocorrencias
FROM (SELECT DISTINCT SUBSTR(data, 1, 7) AS mes FROM base_diaria_dolar_selic) AS d
LEFT JOIN ipca_ibge_mensal AS i ON i.mes = d.mes
LEFT JOIN focus_ipca12m_mensal AS f ON f.mes = d.mes
WHERE i.mes IS NULL OR f.mes IS NULL
UNION ALL
SELECT 'meses duplicados na base integrada', COUNT(*) - COUNT(DISTINCT mes)
FROM base_mensal_integrada
UNION ALL
SELECT 'variacao nula na primeira cotacao', COUNT(*)
FROM base_diaria_dolar_selic
WHERE var_dolar_pct IS NULL AND data = (SELECT MIN(data) FROM base_diaria_dolar_selic)
UNION ALL
SELECT 'variacoes nulas apos a primeira cotacao', COUNT(*)
FROM base_diaria_dolar_selic
WHERE var_dolar_pct IS NULL AND data > (SELECT MIN(data) FROM base_diaria_dolar_selic);

-- 5. Quantas altas, cortes e manutenções da Selic houve em cada ano completo?
-- CASE WHEN dentro de SUM conta cada tipo de decisão. O HAVING mantém só os anos
-- com 12 meses na base (2016 tem só out-dez).
SELECT ano,
       SUM(CASE WHEN decisao_selic = 'alta' THEN 1 ELSE 0 END) AS meses_com_alta,
       SUM(CASE WHEN decisao_selic = 'corte' THEN 1 ELSE 0 END) AS meses_com_corte,
       SUM(CASE WHEN decisao_selic = 'manutenção' THEN 1 ELSE 0 END) AS meses_sem_mudanca,
       ROUND(SUM(mudanca_selic_mes_pp), 2) AS variacao_selic_no_ano_pp,
       MIN(selic_fim_aa) AS selic_minima_aa,
       MAX(selic_fim_aa) AS selic_maxima_aa
FROM vw_painel_mensal
GROUP BY ano
HAVING COUNT(*) = 12
ORDER BY ano;

-- 6. A Selic sobe nos 6 meses seguintes quando a inflação está alta?
-- A VIEW é unida a ela mesma (INNER JOIN): o mês 6 meses depois é calculado com
-- date() e strftime(). Os últimos 6 meses ficam de fora porque não têm par.
WITH pares AS (
    SELECT a.mes,
           a.ipca_12m_pct,
           a.selic_fim_aa AS selic_no_mes_aa,
           d.selic_fim_aa AS selic_6m_depois_aa
    FROM vw_painel_mensal AS a
    INNER JOIN vw_painel_mensal AS d
        ON d.mes = strftime('%Y-%m', date(a.mes || '-01', '+6 months'))
)
SELECT CASE
           WHEN ipca_12m_pct < 3 THEN 'IPCA 12m abaixo de 3%'
           WHEN ipca_12m_pct < 6 THEN 'IPCA 12m de 3% a < 6%'
           ELSE 'IPCA 12m de 6% ou mais'
       END AS faixa_inflacao,
       COUNT(*) AS meses,
       ROUND(AVG(selic_6m_depois_aa - selic_no_mes_aa), 2) AS mudanca_media_selic_6m_pp,
       SUM(CASE WHEN selic_6m_depois_aa > selic_no_mes_aa THEN 1 ELSE 0 END) AS meses_seguidos_de_alta,
       SUM(CASE WHEN selic_6m_depois_aa < selic_no_mes_aa THEN 1 ELSE 0 END) AS meses_seguidos_de_corte
FROM pares
GROUP BY faixa_inflacao
ORDER BY MIN(ipca_12m_pct);

-- 7. Em quantos meses o juro real ex-ante (Selic menos inflação esperada) ficou
-- negativo, moderado ou alto? A subconsulta no SELECT dá o total para o percentual.
SELECT faixa_juro_real,
       COUNT(*) AS meses,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM vw_painel_mensal), 1) AS pct_dos_meses,
       MIN(mes) AS primeiro_mes,
       MAX(mes) AS ultimo_mes,
       ROUND(AVG(juro_real_exante_pp), 2) AS juro_real_exante_medio_pp,
       ROUND(AVG(dolar_medio_rs), 4) AS dolar_medio_rs
FROM vw_painel_mensal
GROUP BY faixa_juro_real
ORDER BY AVG(juro_real_exante_pp);

-- 8. Em que mês de cada ano o dólar médio foi o mais alto?
-- RANK() OVER (PARTITION BY ano ...) numera os meses dentro de cada ano, sem
-- agrupar as linhas. A CTE permite filtrar a posição 1 no WHERE.
WITH ranking AS (
    SELECT ano,
           mes,
           dolar_medio_rs,
           RANK() OVER (PARTITION BY ano ORDER BY dolar_medio_rs DESC) AS posicao
    FROM vw_painel_mensal
)
SELECT ano,
       mes AS mes_do_dolar_mais_alto,
       ROUND(dolar_medio_rs, 4) AS dolar_medio_rs
FROM ranking
WHERE posicao = 1
ORDER BY ano;

-- 9. Em que anos o dólar oscilou mais de um dia para o outro?
-- Usa a base diária: strftime() extrai o ano da data e CAST o converte em número.
-- UPPER(TRIM()) compara o rótulo de dia atípico sem depender de maiúsculas e espaços.
SELECT CAST(strftime('%Y', data) AS INTEGER) AS ano,
       COUNT(*) AS dias_com_variacao,
       ROUND(AVG(ABS(var_dolar_pct)), 3) AS var_abs_media_pct,
       ROUND(MAX(ABS(var_dolar_pct)), 2) AS maior_var_abs_pct,
       SUM(CASE WHEN UPPER(TRIM(atipico)) <> 'NORMAL' THEN 1 ELSE 0 END) AS dias_atipicos
FROM base_diaria_dolar_selic
WHERE var_dolar_pct IS NOT NULL
GROUP BY ano
ORDER BY ano;

-- 10. O mercado (Focus) acertou a inflação de 12 meses que ele mesmo previu?
-- Compara o IPCA realizado com a expectativa feita 12 meses antes (coluna da VIEW
-- criada com LAG). Erro positivo = a inflação veio acima do esperado.
SELECT ano,
       COUNT(*) AS meses,
       ROUND(AVG(focus_feito_12m_antes_pct), 2) AS ipca_esperado_medio_pct,
       ROUND(AVG(ipca_12m_pct), 2) AS ipca_realizado_medio_pct,
       ROUND(AVG(erro_focus_pp), 2) AS erro_medio_pp,
       SUM(CASE WHEN erro_focus_pp > 0 THEN 1 ELSE 0 END) AS meses_acima_do_esperado
FROM vw_painel_mensal
WHERE erro_focus_pp IS NOT NULL
GROUP BY ano
ORDER BY ano;

-- 11. A soma acumulada das mudanças reconstrói a Selic de todos os meses?
-- SUM(...) OVER (ORDER BY mes) acumula as mudanças. Somada à Selic de antes do
-- período, deve dar a Selic de cada mês: 0 divergências esperadas.
WITH acumulado AS (
    SELECT mes,
           selic_fim_aa,
           SUM(mudanca_selic_mes_pp) OVER (ORDER BY mes) AS mudanca_acumulada_pp
    FROM vw_painel_mensal
),
inicio AS (
    SELECT selic_fim_aa - mudanca_selic_mes_pp AS selic_antes_do_periodo_aa
    FROM vw_painel_mensal
    ORDER BY mes
    LIMIT 1
)
SELECT i.selic_antes_do_periodo_aa,
       ROUND(MAX(a.mudanca_acumulada_pp), 2) AS maior_acumulado_pp,
       ROUND(MIN(a.mudanca_acumulada_pp), 2) AS menor_acumulado_pp,
       COUNT(*) AS meses,
       SUM(CASE WHEN ABS(i.selic_antes_do_periodo_aa + a.mudanca_acumulada_pp - a.selic_fim_aa) > 0.000001
                THEN 1 ELSE 0 END) AS divergencias
FROM acumulado AS a
CROSS JOIN inicio AS i;

-- 12. A VIEW final tem nulos, duplicatas ou chaves sem par fora do esperado?
-- COUNT(*) - COUNT(coluna) conta nulos; GROUP BY ... HAVING COUNT(*) > 1 acha
-- duplicatas; LEFT JOIN ... IS NULL acha chaves sem par.
SELECT 'nulos em dolar_var_mes_pct (1º mês, sem mês anterior)' AS verificacao,
       COUNT(*) - COUNT(dolar_var_mes_pct) AS ocorrencias
FROM vw_painel_mensal
UNION ALL
SELECT 'nulos em erro_focus_pp (12 primeiros meses, sem previsão anterior)',
       COUNT(*) - COUNT(erro_focus_pp)
FROM vw_painel_mensal
UNION ALL
SELECT 'nulos nas colunas sem LAG da VIEW',
       (COUNT(*) - COUNT(dolar_var_abs_media_pct)) + (COUNT(*) - COUNT(selic_fim_aa))
       + (COUNT(*) - COUNT(ipca_12m_pct)) + (COUNT(*) - COUNT(focus_ipca12m_esperado_pct))
       + (COUNT(*) - COUNT(juro_real_exante_pp))
FROM vw_painel_mensal
UNION ALL
SELECT 'datas duplicadas na base diária', COUNT(*)
FROM (SELECT data FROM base_diaria_dolar_selic GROUP BY data HAVING COUNT(*) > 1)
UNION ALL
SELECT 'meses da base integrada sem par na VIEW', COUNT(*)
FROM base_mensal_integrada AS b
LEFT JOIN vw_painel_mensal AS v ON v.mes = b.mes
WHERE v.mes IS NULL
UNION ALL
SELECT 'rótulos de faixa_selic que só diferem por maiúsculas ou espaços',
       COUNT(DISTINCT faixa_selic) - COUNT(DISTINCT UPPER(TRIM(faixa_selic)))
FROM base_diaria_dolar_selic;
