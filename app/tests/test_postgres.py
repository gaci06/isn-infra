"""Tests de integración: contra un PostgreSQL de verdad.

Solo se ejecutan si hay uno: en el pipeline, o si defines PGHOST en tu terminal.
"""

import os

import psycopg
import pytest
from fastapi.testclient import TestClient

from notas.api import app
from notas.repositorio import RepositorioPostgres

pytestmark = pytest.mark.skipif(
    "PGHOST" not in os.environ, reason="sin PostgreSQL (PGHOST no definido)"
)


@pytest.fixture
def repo() -> RepositorioPostgres:
    """Un repositorio real, con la tabla vacía en cada test."""
    repositorio = RepositorioPostgres()
    repositorio.contar()  # crea la tabla si no existe
    with psycopg.connect() as con:
        con.execute("TRUNCATE mensajes RESTART IDENTITY")
    return repositorio


def test_guardar_y_leer(repo):
    guardado = repo.guardar("hola")
    assert guardado.id == 1
    assert repo.ultimos(10) == [guardado]
    assert repo.contar() == 1


def test_ultimos_respeta_el_orden_y_el_limite(repo):
    for i in range(5):
        repo.guardar(f"mensaje {i}")
    assert [m.texto for m in repo.ultimos(2)] == ["mensaje 4", "mensaje 3"]


def test_la_base_de_datos_tambien_limita_el_texto(repo):
    with pytest.raises(psycopg.errors.CheckViolation):
        repo.guardar("x" * 281)


def test_la_api_entera_contra_postgres(repo):
    cliente = TestClient(app)
    assert (
        cliente.post("/mensajes", json={"texto": "de punta a punta"}).status_code == 201
    )
    assert cliente.get("/mensajes").json()[0]["texto"] == "de punta a punta"
    assert cliente.get("/salud/bd").json() == {"estado": "ok", "mensajes": 1}


def test_buscar_en_postgres(repo):
    repo.guardar("Hola Azure")
    repo.guardar("adiós")
    repo.guardar("azure otra vez")
    assert [m.texto for m in repo.ultimos(10, "AZURE")] == [
        "azure otra vez",
        "Hola Azure",
    ]
