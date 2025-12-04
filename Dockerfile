FROM python:3.10-slim

# Evitar buffering e definir cache dos modelos
ENV PYTHONUNBUFFERED=1 \
    TRANSFORMERS_CACHE=/models \
    HF_HOME=/models

# Instalar dependências básicas do sistema
RUN apt-get update && apt-get install -y --no-install-recommends \
    git wget curl build-essential \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Criar diretório do app
WORKDIR /app

# Copiar requirements antes para otimizar cache
COPY requirements.txt /app/

# Instalar dependências (NUMPY FIXADO + TORCH CPU COMPATÍVEL + TRANSFORMERS FIXADO)
RUN pip install --no-cache-dir -r requirements.txt

# Copiar o código do seu backend
COPY . /app

# Expor porta do FastAPI
EXPOSE 8000

# Executar API com 1 worker (menos RAM)
CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "1"]
