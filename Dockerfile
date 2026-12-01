FROM python:3.14-slim-bookworm

WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends sqlite3 \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt ./
RUN pip install --no-cache-dir --constraint requirements.txt pandas

COPY gerar_banco.py ./
COPY dados/tratados/ dados/tratados/
COPY sql/ sql/
RUN python gerar_banco.py

ENTRYPOINT ["sqlite3", "-readonly", "-bail", "-header", "-column", "dados/projeto.db"]
