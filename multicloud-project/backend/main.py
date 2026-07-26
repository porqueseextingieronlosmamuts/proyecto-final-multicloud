"""
Backend de la arquitectura MultiCloud.
Se ejecuta EXACTAMENTE igual en Backend 1 (Oracle) y Backend 2 (Google Cloud).
No usa ORM, solo SQLAlchemy Core con SQL crudo (rápido y liviano para VMs de 1GB RAM).
"""
import os
from fastapi import FastAPI, HTTPException
from sqlalchemy import create_engine, text
from sqlalchemy.pool import QueuePool

# --- Configuración vía variables de entorno (ver .env.example) ---
DB_HOST = os.getenv("DB_HOST", "127.0.0.1")   # IP/host del proxy Nginx delante de MySQL
DB_PORT = os.getenv("DB_PORT", "6033")         # puerto del proxy, NO el 3306 real
DB_USER = os.getenv("DB_USER", "app_user")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
DB_NAME = os.getenv("DB_NAME", "multicloud")
INSTANCE_NAME = os.getenv("INSTANCE_NAME", "backend-1")  # para identificar cuál instancia respondió

DATABASE_URL = f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"

engine = create_engine(
    DATABASE_URL,
    poolclass=QueuePool,
    pool_size=3,
    max_overflow=2,
    pool_pre_ping=True,
)

app = FastAPI(title="MultiCloud Project API")


@app.get("/health")
def health():
    """Usado para verificar que ESTA instancia específica está viva (evidencia de balanceo)."""
    return {"status": "ok", "instance": INSTANCE_NAME}


@app.get("/health/db")
def health_db():
    """Verifica la conexión a la base de datos a través del proxy Nginx."""
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return {"status": "ok", "instance": INSTANCE_NAME, "db": "connected"}
    except Exception as e:
        raise HTTPException(status_code=503, detail=f"DB no disponible: {e}")


@app.get("/items")
def list_items():
    """Endpoint de ejemplo: reemplázalo por la lógica real de tu proyecto."""
    with engine.connect() as conn:
        rows = conn.execute(text("SELECT id, nombre, creado_en FROM items ORDER BY id DESC LIMIT 50"))
        return {"instance": INSTANCE_NAME, "items": [dict(r._mapping) for r in rows]}


@app.post("/items")
def create_item(nombre: str):
    """Ejemplo de escritura, para demostrar integración real con la BD (no solo lectura)."""
    with engine.begin() as conn:
        result = conn.execute(
            text("INSERT INTO items (nombre) VALUES (:nombre)"),
            {"nombre": nombre},
        )
        return {"instance": INSTANCE_NAME, "id": result.lastrowid, "nombre": nombre}
