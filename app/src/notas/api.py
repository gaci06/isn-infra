"""Las rutas de la API."""

import logging
import os
from typing import Annotated

from fastapi import Depends, FastAPI, Query
from fastapi.responses import JSONResponse

from notas.modelos import Mensaje, MensajeNuevo
from notas.repositorio import Repositorio, RepositorioPostgres

# La versión la pone la imagen (el commit). Sin imagen, "local".
VERSION = os.environ.get("APP_VERSION", "local")

log = logging.getLogger("uvicorn.error")
app = FastAPI(title="Notas · Lab 9", version=VERSION)


def obtener_repositorio() -> Repositorio:
    """La API pide el repositorio aquí. Los tests lo cambian por uno falso."""
    return RepositorioPostgres()


Repo = Annotated[Repositorio, Depends(obtener_repositorio)]


@app.get("/")
def inicio() -> dict:
    return {"aplicacion": "notas", "version": VERSION, "documentacion": "/docs"}


@app.get("/salud")
def salud() -> dict:
    """¿El proceso responde? No mira la base de datos."""
    return {"estado": "ok", "version": VERSION}


@app.get("/salud/bd", response_model=None)
def salud_bd(repo: Repo) -> dict | JSONResponse:
    """¿Llega a la base de datos?"""
    try:
        total = repo.contar()
    except Exception as error:  # cualquier fallo de conexión cuenta
        log.error("Sin base de datos: %s", error)
        return JSONResponse(
            status_code=503,
            content={"estado": "error", "detalle": type(error).__name__},
        )
    return {"estado": "ok", "mensajes": total}


@app.post("/mensajes", status_code=201)
def crear_mensaje(nuevo: MensajeNuevo, repo: Repo) -> Mensaje:
    return repo.guardar(nuevo.texto)


@app.get("/mensajes")
def listar_mensajes(
    repo: Repo,
    n: Annotated[int, Query(ge=1, le=100)] = 20,
    buscar: Annotated[str | None, Query(max_length=50)] = None,
) -> list[Mensaje]:
    return repo.ultimos(n, buscar)
