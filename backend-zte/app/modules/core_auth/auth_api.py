from fastapi import APIRouter, Depends
from app.core.security import get_current_user
from app.modules.core_auth.auth_schema import UserLoginRequest, UserRegisterRequest, UserRegisterResponse, UserLoginResponse, UserProfileInfo
from app.modules.core_auth.auth_service import AuthService

router = APIRouter(tags=["Authentification Globale"])


@router.post("/register", response_model=UserRegisterResponse, status_code=201)
def register(data: UserRegisterRequest, service: AuthService = Depends()):
    res = service.register_global_user(data.name, data.phone, data.password)
    return UserRegisterResponse(success=True, user_id=res["user_id"], message="Compte créé avec succès !")


@router.post("/login", response_model=UserLoginResponse)
def login(data: UserLoginRequest, service: AuthService = Depends()):
    """
    Login JSON uniquement : {"username": "<téléphone>", "password": "..."}.
    (Le username = numéro de téléphone utilisé à l'inscription.)
    """
    return service.login_global_user(data.username, data.password)


@router.get("/me", response_model=UserLoginResponse)
def me(current_user: dict = Depends(get_current_user), service: AuthService = Depends()):
    """
    Rafraîchit le profil ET le token de l'utilisateur connecté. Le frontend
    doit remplacer son token stocké par celui renvoyé ici — voir le
    docstring de AuthService.get_profile pour le pourquoi (sinon les
    endpoints protégés par require_zte_pdv continuent de 403 après une
    approbation admin, même si le statut affiché passe à "approved").
    """
    return service.get_profile(current_user["id"])