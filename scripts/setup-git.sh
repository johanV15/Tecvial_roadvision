#!/bin/bash
# Script para inicializar y subir el proyecto a GitHub
# USO: bash scripts/setup-git.sh TU_USUARIO_GITHUB

GITHUB_USER=${1:-"tu-usuario"}
REPO_NAME="tecvial-roadvision"

echo "🚀 Inicializando repositorio Git..."
git init
git branch -M main

echo "📦 Agregando archivos..."
git add .
git commit -m "feat: estructura inicial Tecvial Roadvision

- Backend FastAPI con fotogrametría inversa
- Frontend React 18 + TypeScript
- Schema PostgreSQL + PostGIS
- Docker Compose completo
- CI/CD con GitHub Actions
- Motor de medición con DepthAnything"

echo ""
echo "✅ Commit inicial listo."
echo ""
echo "Ahora sigue estos pasos:"
echo ""
echo "1. Crea el repositorio en GitHub:"
echo "   https://github.com/new"
echo "   Nombre: $REPO_NAME"
echo "   Visibilidad: Private (recomendado para TG)"
echo ""
echo "2. Conecta y sube:"
echo "   git remote add origin https://github.com/$GITHUB_USER/$REPO_NAME.git"
echo "   git push -u origin main"
echo ""
echo "3. Verifica en:"
echo "   https://github.com/$GITHUB_USER/$REPO_NAME"
