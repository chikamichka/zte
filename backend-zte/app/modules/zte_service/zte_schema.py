from pydantic import BaseModel, Field
from typing import Optional

class ZTEOnboardingRequest(BaseModel):
    wilaya: str = Field(..., description="Wilaya / Ville du Point de Vente")
    address: Optional[str] = None

class ZTEOnboardingResponse(BaseModel):
    success: bool
    message: str

class IMEIClaimResponse(BaseModel):
    success: bool
    message: str
    imei: str
    product_name: str
    bonus_amount: float
    activated: bool
    status: str = Field(..., description="Statut de la réclamation ('claimed' ou 'pending')")
