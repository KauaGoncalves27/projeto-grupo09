# Diagrama do fluxo (pipeline): Grupo 9

```mermaid
flowchart TD
    subgraph P[Fonte principal: Banco Central / SGS]
        D1[Dólar PTAX, série 1<br/>parte 1 + parte 2]
        S1[Meta Selic, série 432<br/>parte 1 + parte 2]
    end
    subgraph N[Fontes novas]
        I[IBGE / SIDRA 1737<br/>IPCA mensal + 12 meses]
        F[BCB / Olinda: Focus<br/>IPCA esperado 12 meses]
    end

    D1 -->|pd.concat| DL[Dólar limpo<br/>2.508 dias]
    S1 -->|pd.concat| SL[Selic limpa<br/>3.652 dias]
    DL & SL -->|"Merge 1: left, one_to_one, indicator<br/>remove 1.144 fins de semana e feriados"| BD[Base diária<br/>2.508 × 11]
    BD -->|groupby mês| BM[Base mensal 120]
    SL -->|"resample: Selic do fim do mês<br/>DataFrame.join (índice)"| BM
    I -->|"limpeza + conferência 12m<br/>(merge outer)"| IL[IPCA 120 meses]
    F -->|"recorte N/0 + resample mensal"| FL[Focus 120 meses]
    BM -->|"Merge 2: left, one_to_one, indicator"| M2[Base + IPCA]
    IL --> M2
    M2 -->|"Merge 3: índice, inner, one_to_one, indicator"| FIN[base_mensal_integrada<br/>120 × 15]
    FL --> FIN
    FIN --> SQL[(SQLite: notebook 02)]
    BD --> SQL
    IL --> SQL
    FL --> SQL
    SQL -->|"CTE + LAG + CASE WHEN<br/>sql/vw_painel_mensal.sql"| VW[VIEW vw_painel_mensal<br/>120 × 24]
    VW -->|"notebook 03"| EDA[EDA, hipóteses H1 a H5<br/>e gráficos em figuras/]
```

Chave harmonizada: **data** (diário) e **mês** (`Period[M]`, gravado como texto `AAAA-MM`).
