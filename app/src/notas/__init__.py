"""API de mensajes del Lab 9."""


def main() -> None:
    """Arranca la API en el puerto 8000. Es lo que ejecuta `uv run notas`."""
    import uvicorn

    uvicorn.run("notas.api:app", host="0.0.0.0", port=8000)
