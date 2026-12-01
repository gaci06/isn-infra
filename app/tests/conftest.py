"""Piezas comunes de los tests."""

from datetime import UTC, datetime

import pytest
from fastapi.testclient import TestClient

from notas.api import app, obtener_repositorio
from notas.modelos import Mensaje


class RepositorioFalso:
    """Un repositorio en memoria: sin base de datos, sin red, instantáneo."""

    def __init__(self) -> None:
        self.mensajes: list[Mensaje] = []
        self.roto = False

    def contar(self) -> int:
        if self.roto:
            raise ConnectionError("no hay base de datos")
        return len(self.mensajes)

    def guardar(self, texto: str) -> Mensaje:
        mensaje = Mensaje(
            id=len(self.mensajes) + 1, texto=texto, creado=datetime.now(UTC)
        )
        self.mensajes.append(mensaje)
        return mensaje

    def ultimos(self, n: int, buscar: str | None = None) -> list[Mensaje]:
        encontrados = [
            m for m in self.mensajes if not buscar or buscar.lower() in m.texto.lower()
        ]
        return list(reversed(encontrados))[:n]


@pytest.fixture
def repo() -> RepositorioFalso:
    return RepositorioFalso()


@pytest.fixture
def cliente(repo: RepositorioFalso):
    """La API de verdad, pero con el repositorio falso."""
    app.dependency_overrides[obtener_repositorio] = lambda: repo
    yield TestClient(app)
    app.dependency_overrides.clear()
