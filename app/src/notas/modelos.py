"""Los datos que entran y salen de la API."""

from datetime import datetime

from pydantic import BaseModel, Field, field_validator

MAX_TEXTO = 280


class MensajeNuevo(BaseModel):
    """Lo que envía quien crea un mensaje."""

    texto: str = Field(min_length=1, max_length=MAX_TEXTO)

    @field_validator("texto")
    @classmethod
    def sin_espacios_sobrantes(cls, valor: str) -> str:
        valor = valor.strip()
        if not valor:
            raise ValueError("el texto no puede estar vacío")
        return valor


class Mensaje(BaseModel):
    """Un mensaje guardado."""

    id: int
    texto: str
    creado: datetime
