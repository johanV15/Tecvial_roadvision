from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.core.config import settings
from app.api.routes import auth, projects, measurements, gis, reports, media, gps

@asynccontextmanager
async def lifespan(app: FastAPI):
    print(f"🚀 {settings.app_name} arriba en modo {settings.app_env}")
    yield
    print("🛑 Apagando servidor...")

app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    description="Tecvial Roadvision — Sistema de medición vial con fotogrametría inversa e IA",
    lifespan=lifespan,
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Rutas
app.include_router(auth.router,         prefix="/api/v1/auth",         tags=["Auth"])
app.include_router(projects.router,     prefix="/api/v1/projects",     tags=["Proyectos"])
app.include_router(measurements.router, prefix="/api/v1/measurements", tags=["Mediciones"])
app.include_router(gis.router,          prefix="/api/v1/gis",          tags=["GIS"])
app.include_router(reports.router,      prefix="/api/v1/reports",      tags=["Reportes"])
app.include_router(media.router,        prefix="/api/v1/media",        tags=["Media"])
app.include_router(gps.router,          prefix="/api/v1/gps",          tags=["GPS"])

@app.get("/", tags=["Health"])
async def root():
    return {"status": "ok", "app": settings.app_name, "version": "1.0.0"}

@app.get("/health", tags=["Health"])
async def health():
    return {"status": "healthy"}
