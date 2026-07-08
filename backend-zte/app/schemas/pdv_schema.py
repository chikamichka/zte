# app/schemas/pdv_schema.py
from pydantic import BaseModel, EmailStr, Field
from typing import Optional

class PDVRegisterRequest(BaseModel):
    name:     str      = Field(..., description="Nom du Point de Vente")
    email:    EmailStr = Field(..., description="Email de connexion")
    password: str      = Field(..., min_length=6)
    phone:    Optional[str] = None
    address:  Optional[str] = None
    wilaya:   Optional[str] = Field(None, description="Wilaya / Ville")

class PDVRegisterResponse(BaseModel):
    success: bool
    user_id: int
    message: str

class PDVLoginRequest(BaseModel):
    username: str
    password: str

class PDVUserInfo(BaseModel):
    id:         int
    name:       str
    username:   str
    partner_id: int
    type:       str
    wilaya:     Optional[str] = None
    phone:      Optional[str] = None 

class PDVLoginResponse(BaseModel):
    access_token: str
    token_type:   str = "bearer"
    user:         PDVUserInfo

class PDVUpgradeResponse(BaseModel):
    success: bool
    message: str

# ── Solde / Recharge ────────────────────────────────────────────────────────

class PDVRedeemRequest(BaseModel):
    operator: str   = Field(..., description="Nom de l'opérateur (ex: Mobilis, Djezzy, Ooredoo)")
    phone:    str   = Field(..., description="Numéro de téléphone à recharger")
    amount:   float = Field(..., gt=0, description="Montant de la recharge (DA)")

class PDVRedeemResponse(BaseModel):
    new_balance: float


class PDVBonusLine(BaseModel):
    date:         str
    imei:         Optional[str] = None
    product_name: str
    bonus_amount: float

class PDVBonusHistoryResponse(BaseModel):
    history:     list[PDVBonusLine]
    total_bonus: float
    count:       int

class PDVRedemptionLine(BaseModel):
    date:     str
    operator: str
    phone:    str
    amount:   float

class PDVRedemptionHistoryResponse(BaseModel):
    history:        list[PDVRedemptionLine]
    total_redeemed: float
    count:          int