# 🏗️ Tecvial Roadvision

> Sistema de medición vial automatizada usando fotogrametría inversa e inteligencia artificial.

[![CI/CD](https://github.com/tu-usuario/tecvial-roadvision/actions/workflows/ci.yml/badge.svg)](https://github.com/tu-usuario/tecvial-roadvision/actions)
[![Python](https://img.shields.io/badge/Python-3.11-blue)](https://python.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.111-green)](https://fastapi.tiangolo.com)
[![React](https://img.shields.io/badge/React-18-blue)](https://react.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+PostGIS-blue)](https://postgis.net)

---

## ¿Qué es Tecvial Roadvision?

Tecvial Roadvision es una plataforma para la **inspección y medición de anomalías viales** (huecos, grietas, rodaduras) a partir de video 360°, usando:

- **Fotogrametría inversa**: Convierte píxeles → metros reales
- **DepthAnything (IA)**: Estima profundidad monocular
- **GIS con PostGIS**: Almacena geometrías y capas vectoriales
- **Análisis temporal**: Detecta degradación y prioriza intervenciones

---

## Estructura del Proyecto

```
tecvial-roadvision/
├── backend/                    # API FastAPI (Python)
│   ├── app/
│   │   ├── api/routes/         # Endpoints REST
│   │   ├── core/               # Config, DB, seguridad
│   │   ├── models/             # Modelos SQLAlchemy
│   │   ├── schemas/            # Pydantic schemas
│   │   ├── services/           # Lógica de negocio
│   │   │   ├── measurement/    # Motor fotogramétrico
│   │   │   ├── gis/            # Servicios GIS
│   │   │   ├── report/         # Generador PDF
│   │   │   └── analysis/       # Degradación temporal
│   │   └── workers/            # Tareas Celery
│   ├── tests/                  # Tests unitarios e integración
│   ├── alembic/                # Migraciones de BD
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/                   # React 18 + TypeScript
│   ├── src/
│   │   ├── components/         # Componentes reutilizables
│   │   ├── pages/              # Vistas principales
│   │   ├── hooks/              # Custom hooks
│   │   ├── services/           # Llamadas a API
│   │   ├── store/              # Estado global (Zustand)
│   │   └── types/              # TypeScript types
│   ├── package.json
│   └── Dockerfile
├── database/
│   ├── schema.sql              # Schema completo con PostGIS
│   └── seeds/seed.sql          # Datos de prueba
├── .github/workflows/          # CI/CD con GitHub Actions
├── docker-compose.yml          # Orquestación completa
├── Makefile                    # Comandos útiles
├── .env.example                # Variables de entorno
└── README.md
```

---

## Inicio Rápido

### Requisitos
- Docker + Docker Compose
- Git

### 1. Clonar el repositorio
```bash
git clone https://github.com/tu-usuario/tecvial-roadvision.git
cd tecvial-roadvision
```

### 2. Configurar variables de entorno
```bash
cp .env.example .env
# Editar .env con tus valores
```

### 3. Levantar servicios
```bash
make up
# o manualmente:
docker-compose up -d
```

### 4. Ejecutar migraciones
```bash
make migrate
```

### 5. Abrir la aplicación
| Servicio | URL |
|---------|-----|
| Frontend | http://localhost:5173 |
| API Docs | http://localhost:8000/docs |
| MinIO Console | http://localhost:9001 |

---

## Desarrollo

### Backend
```bash
cd backend
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### Frontend
```bash
cd frontend
npm install
npm run dev
```

### Tests
```bash
make test-backend
make test-frontend
```

---

## Stack Tecnológico

| Capa | Tecnología |
|------|-----------|
| Backend | FastAPI + Python 3.11 |
| Frontend | React 18 + TypeScript + Vite |
| Base de Datos | PostgreSQL 15 + PostGIS 3.3 |
| Cache | Redis 7 |
| Queue | Celery + Redis |
| Storage | MinIO (compatible S3) |
| AI | DepthAnything (HuggingFace) |
| Contenedores | Docker + Docker Compose |
| CI/CD | GitHub Actions |

---

## Módulos

### Etapa 1 — MVP
- **M-01** Motor de medición (fotogrametría inversa)
- **M-02** Visor 360° interactivo
- **M-03** Sincronización GPS-Frame
- **M-04** Mapa GIS interactivo
- **M-05** Generador de reportes PDF

### Etapa 2 — Extensión Inteligente
- **M-06** Gemelo digital vial (análisis temporal)
- **M-07** App AR para campo
- **M-08** Índice de prioridad
- **M-09** API abierta (OpenAPI 3.0)

---

## Contribuir

1. Fork del repo
2. Crear rama: `git checkout -b feature/mi-feature`
3. Commit: `git commit -m 'feat: agregar mi feature'`
4. Push: `git push origin feature/mi-feature`
5. Abrir Pull Request

---

## Licencia

MIT — Ver [LICENSE](LICENSE) para detalles.

---

**Desarrollado como Trabajo de Grado — Grupo de Investigación Mapeo Móvil**
