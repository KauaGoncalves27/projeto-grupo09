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
