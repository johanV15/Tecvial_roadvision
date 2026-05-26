from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.core.security import verify_password, create_access_token, get_password_hash
from app.schemas.auth import Token, UserCreate, UserOut

router = APIRouter()

@router.post("/login", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends(), db: AsyncSession = Depends(get_db)):
    # TODO: buscar usuario en BD y verificar contraseña
    raise HTTPException(status_code=status.HTTP_501_NOT_IMPLEMENTED, detail="Implementar")

@router.post("/register", response_model=UserOut, status_code=201)
async def register(user_in: UserCreate, db: AsyncSession = Depends(get_db)):
    # TODO: crear usuario en BD
    raise HTTPException(status_code=status.HTTP_501_NOT_IMPLEMENTED, detail="Implementar")

@router.get("/me", response_model=UserOut)
async def get_me(db: AsyncSession = Depends(get_db)):
    # TODO: retornar usuario autenticado
    raise HTTPException(status_code=status.HTTP_501_NOT_IMPLEMENTED, detail="Implementar")
