"""Dónde se guardan los mensajes."""

from typing import Protocol

import psycopg
from psycopg.rows import class_row

from notas.modelos import Mensaje

CREAR_TABLA = """
CREATE TABLE IF NOT EXISTS mensajes (
    id serial PRIMARY KEY,
    texto text NOT NULL CHECK (length(texto) <= 280),
    creado timestamptz NOT NULL DEFAULT now()
)
"""


class Repositorio(Protocol):
    """Lo que la API necesita de un almacén de mensajes, sea cual sea."""

    def contar(self) -> int: ...
    def guardar(self, texto: str) -> Mensaje: ...
    def ultimos(self, n: int, buscar: str | None = None) -> list[Mensaje]: ...


class RepositorioPostgres:
    """Guarda los mensajes en PostgreSQL.

    No hay ningún dato de conexión en el código: psycopg los lee de las
    variables de entorno PGHOST, PGDATABASE, PGUSER, PGPASSWORD y PGSSLMODE.
    """

    _tabla_lista = False

    def _conectar(self) -> psycopg.Connection:
        con = psycopg.connect(connect_timeout=5)
        if not RepositorioPostgres._tabla_lista:
            con.execute(CREAR_TABLA)
            con.commit()
            RepositorioPostgres._tabla_lista = True
        return con

    def contar(self) -> int:
        with self._conectar() as con:
            fila = con.execute("SELECT count(*) FROM mensajes").fetchone()
            return fila[0] if fila else 0

    def guardar(self, texto: str) -> Mensaje:
        with self._conectar() as con, con.cursor(row_factory=class_row(Mensaje)) as cur:
            cur.execute(
                "INSERT INTO mensajes (texto) VALUES (%s) RETURNING id, texto, creado",
                (texto,),
            )
            mensaje = cur.fetchone()
            assert mensaje is not None
            return mensaje

    def ultimos(self, n: int, buscar: str | None = None) -> list[Mensaje]:
        patron = f"%{buscar}%" if buscar else "%"
        with self._conectar() as con, con.cursor(row_factory=class_row(Mensaje)) as cur:
            cur.execute(
                "SELECT id, texto, creado FROM mensajes"
                " WHERE texto ILIKE %s ORDER BY id DESC LIMIT %s",
                (patron, n),
            )
            return cur.fetchall()
