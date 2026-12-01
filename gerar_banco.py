"""Carrega os CSVs tratados do Grupo 9 em dados/projeto.db."""

import sqlite3
from contextlib import closing
from pathlib import Path
from tempfile import NamedTemporaryFile

import pandas as pd


BASE = Path(__file__).resolve().parent
TRATADOS = BASE / "dados" / "tratados"
BANCO = BASE / "dados" / "projeto.db"
VIEW_FINAL = BASE / "sql" / "vw_painel_mensal.sql"

ESQUEMAS = {
    "base_diaria_dolar_selic": {
        "data": "TEXT PRIMARY KEY NOT NULL",
        "ano": "INTEGER NOT NULL",
        "mes": "INTEGER NOT NULL",
        "dia_semana": "TEXT NOT NULL",
        "dolar_rs": "REAL NOT NULL",
        "var_dolar_pct": "REAL",
        "atipico": "TEXT NOT NULL",
        "selic_meta_aa": "REAL NOT NULL",
        "faixa_selic": "TEXT NOT NULL",
        "mudou_selic": "INTEGER NOT NULL CHECK (mudou_selic IN (0, 1))",
        "mudanca_selic_pp": "REAL NOT NULL",
    },
    "ipca_ibge_mensal": {
        "mes": "TEXT PRIMARY KEY NOT NULL",
        "ipca_mensal_pct": "REAL NOT NULL",
        "ipca_12m_pct": "REAL NOT NULL",
    },
    "focus_ipca12m_mensal": {
        "mes": "TEXT PRIMARY KEY NOT NULL",
        "focus_ipca12m_esperado_pct": "REAL NOT NULL",
        "focus_boletins_mes": "INTEGER NOT NULL",
        "focus_respondentes_medio": "REAL NOT NULL",
    },
    "base_mensal_integrada": {
        "mes": "TEXT PRIMARY KEY NOT NULL",
        "ano": "INTEGER NOT NULL",
        "dolar_medio_rs": "REAL NOT NULL",
        "dolar_fim_rs": "REAL NOT NULL",
        "dias_uteis": "INTEGER NOT NULL",
        "dias_atipicos": "INTEGER NOT NULL",
        "selic_fim_aa": "REAL NOT NULL",
        "mudancas_selic": "INTEGER NOT NULL",
        "mudanca_selic_mes_pp": "REAL NOT NULL",
        "ipca_mensal_pct": "REAL NOT NULL",
        "ipca_12m_pct": "REAL NOT NULL",
        "focus_ipca12m_esperado_pct": "REAL NOT NULL",
        "juro_real_expost_pp": "REAL NOT NULL",
        "juro_real_exante_pp": "REAL NOT NULL",
        "focus_boletins_mes": "INTEGER NOT NULL",
    },
    "relatorio_alteracoes": {
        "etapa": "TEXT NOT NULL",
        "serie": "TEXT NOT NULL",
        "data_referencia": "TEXT NOT NULL",
        "coluna": "TEXT NOT NULL",
        "valor_original": "TEXT",
        "valor_novo": "TEXT",
        "regra": "TEXT NOT NULL",
    },
}


def gerar_banco(tratados: Path = TRATADOS, banco: Path = BANCO) -> dict[str, int]:
    """Recria o banco e publica o arquivo somente após validar toda a carga."""
    tipos_pandas = {"TEXT": "string", "INTEGER": "Int64", "REAL": "float64"}
    contagens = {}
    banco.parent.mkdir(parents=True, exist_ok=True)

    # O arquivo temporário fica no mesmo diretório para permitir a troca atômica.
    with NamedTemporaryFile(dir=banco.parent, prefix=f".{banco.name}.", delete=False) as arquivo:
        temporario = Path(arquivo.name)

    try:
        with closing(sqlite3.connect(temporario)) as conexao:
            for tabela, esquema in ESQUEMAS.items():
                tipos = {
                    coluna: tipos_pandas[definicao.split()[0]]
                    for coluna, definicao in esquema.items()
                }
                if tabela == "base_diaria_dolar_selic":
                    tipos["mudou_selic"] = "boolean"
                df = pd.read_csv(
                    tratados / f"{tabela}.csv", encoding="utf-8-sig",
                    dtype=tipos, float_precision="round_trip",
                )
                if set(df.columns) != set(esquema) or df.empty:
                    raise ValueError(f"{tabela}: CSV vazio ou com colunas diferentes do esquema.")
                if tabela == "base_diaria_dolar_selic":
                    df["mudou_selic"] = df["mudou_selic"].astype("Int64")

                colunas = ", ".join(f"{coluna} {tipo}" for coluna, tipo in esquema.items())
                conexao.execute(f"CREATE TABLE {tabela} ({colunas}) STRICT")
                df.to_sql(tabela, conexao, if_exists="append", index=False)
                (contagem,) = conexao.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()
                if contagem != len(df):
                    raise RuntimeError(f"{tabela}: contagem do SQLite difere da contagem do CSV.")
                contagens[tabela] = contagem

            # A VIEW final (EDA) precisa ter um registro por mês da base integrada.
            conexao.executescript(VIEW_FINAL.read_text(encoding="utf-8"))
            (contagem,) = conexao.execute("SELECT COUNT(*) FROM vw_painel_mensal").fetchone()
            if contagem != contagens["base_mensal_integrada"]:
                raise RuntimeError("vw_painel_mensal: contagem difere da base mensal integrada.")
            contagens["vw_painel_mensal"] = contagem

            if conexao.execute("PRAGMA integrity_check").fetchall() != [("ok",)]:
                raise RuntimeError("Falha na verificação de integridade do banco SQLite.")
        temporario.chmod(0o644)
        temporario.replace(banco)
    finally:
        temporario.unlink(missing_ok=True)

    return contagens


if __name__ == "__main__":
    for nome, linhas in gerar_banco().items():
        print(f"{nome}: {linhas} linhas")
    print(f"Banco gerado em {BANCO}")
