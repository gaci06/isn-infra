# ---------- Etapa 1: construir el entorno con uv ----------
FROM python:3.12-slim AS construccion
RUN pip install --no-cache-dir uv==0.13.9
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=0
WORKDIR /app

# Primero solo las dependencias: esta capa se reutiliza mientras no cambie uv.lock
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

# Después tu código, que cambia en cada commit
COPY README.md ./
COPY src ./src
RUN uv sync --locked --no-dev --no-editable

# ---------- Etapa 2: solo lo necesario para ejecutar ----------
FROM python:3.12-slim
RUN useradd --create-home --uid 10001 app
COPY --from=construccion --chown=app:app /app/.venv /app/.venv
ENV PATH="/app/.venv/bin:$PATH" PYTHONUNBUFFERED=1

# La versión la pone el pipeline: el commit del que sale la imagen
ARG VERSION=local
ENV APP_VERSION=$VERSION

USER app
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["python", "-c", \
       "import urllib.request as u; u.urlopen('http://localhost:8000/salud', timeout=2)"]
CMD ["notas"]
