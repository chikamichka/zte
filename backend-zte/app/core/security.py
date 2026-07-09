from jose import jwt, JWTError
from app.core.config import settings
from datetime import datetime, timedelta, timezone
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer

SECRET_KEY = settings.JWT_SECRET_KEY
ALGORITHM  = settings.JWT_ALGORITHM

# Endpoint global de login pour Swagger UI
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")

def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    to_encode.update({"exp": datetime.now(timezone.utc) + timedelta(hours=24)})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

def verify_token(token: str) -> dict | None:
    try:
        return jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    except JWTError:
        return None

# Pour n'importe quelle page de l'application 
def get_current_user(token: str = Depends(oauth2_scheme)) -> dict:
    payload = verify_token(token)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token invalide ou expiré",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return payload

# Guardien strict : Uniquement pour les routes du module ZTE (ex: scans d'IMEI)
def require_zte_pdv(current_user: dict = Depends(get_current_user)) -> dict:
    user_services = current_user.get("services", [])
    zte_service = next((s for s in user_services if s.get("code") == "ZTE"), None)
    
    if not zte_service or zte_service.get("status") != "approved":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Accès refusé. Vous devez d'abord activer le service PDV ZTE."
        )
    return current_user