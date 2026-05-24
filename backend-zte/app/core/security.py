# app/core/security.py
from jose import jwt, JWTError
from app.core.config import settings
from datetime import datetime, timedelta, timezone
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer

SECRET_KEY = settings.JWT_SECRET_KEY
ALGORITHM  = settings.JWT_ALGORITHM

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/pdv/login")


# ─── Tokens ──────────────────────────────────────────────────────

def create_access_token(data: dict) -> str:
    return _create_token(data, timedelta(hours=24))

def create_refresh_token(data: dict) -> str:
    return _create_token(data, timedelta(days=7))

def _create_token(data: dict, expires_delta: timedelta) -> str:
    to_encode = data.copy()
    to_encode.update({"exp": datetime.now(timezone.utc) + expires_delta})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


# ─── Vérification ────────────────────────────────────────────────

def verify_token(token: str) -> dict | None:
    try:
        return jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except JWTError:
        return None


# ─── Guard PDV ───────────────────────────────────────────────────

def get_current_pdv(token: str = Depends(oauth2_scheme)) -> dict:
    payload = verify_token(token)
    if not payload or payload.get("type") != "pdv":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token invalide, expiré ou type de compte incorrect",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return payload