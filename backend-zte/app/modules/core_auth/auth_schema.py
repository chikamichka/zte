from pydantic import BaseModel, Field
from typing import List

class UserRegisterRequest(BaseModel):
    name: str = Field(..., description="Nom complet")
    phone: str = Field(..., description="Téléphone (Sert de login unique)")
    password: str = Field(..., min_length=6)

class UserLoginRequest(BaseModel):
    username: str = Field(..., description="Numéro de téléphone de l'utilisateur")
    password: str = Field(..., min_length=6, description="Mot de passe Odoo")
    
class UserRegisterResponse(BaseModel):
    success: bool
    user_id: int
    message: str

class UserServiceStatus(BaseModel):
    code: str            # ex: "ZTE"
    status: str          # ex: "not_activated", "pending", "approved"

class UserProfileInfo(BaseModel):
    id: int
    name: str
    username: str
    partner_id: int
    services: List[UserServiceStatus] = []

class UserLoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserProfileInfo