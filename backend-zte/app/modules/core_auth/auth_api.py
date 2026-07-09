from fastapi import APIRouter, Depends,Form
from fastapi.security import OAuth2PasswordRequestForm
from app.modules.core_auth.auth_schema import UserLoginRequest,UserRegisterRequest, UserRegisterResponse, UserLoginResponse
from app.modules.core_auth.auth_service import AuthService
from typing import Optional
router = APIRouter( tags=["Authentification Globale"])
@router.post("/register", response_model=UserRegisterResponse, status_code=201)
def register(data: UserRegisterRequest, service: AuthService = Depends()):
    res = service.register_global_user(data.name, data.phone, data.password)
    return UserRegisterResponse(success=True, user_id=res["user_id"], message="Compte créé avec succès !")

@router.post("/login", response_model=UserLoginResponse)
def login(
    # 1. Utilisé par le mobile (JSON) -> Devient optionnel pour FastAPI
    json_data: Optional[UserLoginRequest] = None,
    
    # 2. Utilisé par Swagger (Formulaire) -> Récupère les champs si envoyés en form-data
    username: Optional[str] = Form(None),
    password: Optional[str] = Form(None),
    
    service: AuthService = Depends()
):
    # Si la requête vient du mobile (JSON)
    if json_data:
        return service.login_global_user(json_data.username, json_data.password)
    
    # Si la requête vient de Swagger (Formulaire)
    if username and password:
        return service.login_global_user(username, password)
        
    # Sécurité au cas où aucun des deux formats n'est fourni
    from fastapi import HTTPException
    raise HTTPException(status_code=422, detail="Identifiants manquants (JSON ou Formulaire requis)")