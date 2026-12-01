"""Tests unitarios: la API con un repositorio falso. No necesitan nada más."""

import pytest

from notas.modelos import MAX_TEXTO


def test_salud_responde_con_la_version(cliente):
    respuesta = cliente.get("/salud")
    assert respuesta.status_code == 200
    assert respuesta.json() == {"estado": "ok", "version": "local"}


def test_crear_y_listar_del_mas_nuevo_al_mas_viejo(cliente):
    cliente.post("/mensajes", json={"texto": "primero"})
    cliente.post("/mensajes", json={"texto": "segundo"})
    textos = [m["texto"] for m in cliente.get("/mensajes").json()]
    assert textos == ["segundo", "primero"]


def test_quita_los_espacios_de_los_extremos(cliente):
    respuesta = cliente.post("/mensajes", json={"texto": "  hola  "})
    assert respuesta.status_code == 201
    assert respuesta.json()["texto"] == "hola"


@pytest.mark.parametrize("texto", ["", "   "])
def test_texto_vacio_da_422(cliente, texto):
    assert cliente.post("/mensajes", json={"texto": texto}).status_code == 422


def test_texto_en_el_limite_se_acepta(cliente):
    respuesta = cliente.post("/mensajes", json={"texto": "x" * MAX_TEXTO})
    assert respuesta.status_code == 201


def test_texto_demasiado_largo_da_422(cliente):
    respuesta = cliente.post("/mensajes", json={"texto": "x" * (MAX_TEXTO + 1)})
    assert respuesta.status_code == 422


@pytest.mark.parametrize("n", [0, 101])
def test_n_fuera_de_rango_da_422(cliente, n):
    assert cliente.get(f"/mensajes?n={n}").status_code == 422


def test_salud_bd_cuenta_los_mensajes(cliente, repo):
    repo.guardar("uno")
    assert cliente.get("/salud/bd").json() == {"estado": "ok", "mensajes": 1}


def test_salud_bd_sin_base_de_datos_da_503(cliente, repo):
    repo.roto = True
    respuesta = cliente.get("/salud/bd")
    assert respuesta.status_code == 503
    assert respuesta.json()["estado"] == "error"


def test_buscar_filtra_sin_distinguir_mayusculas(cliente):
    cliente.post("/mensajes", json={"texto": "Hola Azure"})
    cliente.post("/mensajes", json={"texto": "adiós"})
    textos = [m["texto"] for m in cliente.get("/mensajes?buscar=azure").json()]
    assert textos == ["Hola Azure"]
