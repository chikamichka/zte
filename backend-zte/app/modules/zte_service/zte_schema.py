from pydantic import BaseModel, Field
from typing import Optional


class ZTEOnboardingRequest(BaseModel):
    store_name: Optional[str] = Field(None, description="Nom du Point de Vente (par défaut : nom de l'utilisateur)")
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


# ── Solde / Recharge ────────────────────────────────────────────────────────

class PDVRedeemRequest(BaseModel):
    operator: str = Field(..., description="Nom de l'opérateur (ex: Mobilis, Djezzy, Ooredoo)")
    phone: str = Field(..., description="Numéro de téléphone à recharger")
    amount: float = Field(..., gt=0, description="Montant de la recharge (DA)")


class PDVRedeemResponse(BaseModel):
    new_balance: float


class PDVBonusLine(BaseModel):
    date: str
    imei: Optional[str] = None
    product_name: str
    bonus_amount: float


class PDVBonusHistoryResponse(BaseModel):
    history: list[PDVBonusLine]
    total_bonus: float
    count: int


class PDVRedemptionLine(BaseModel):
    date: str
    operator: str
    phone: str
    amount: float


class PDVRedemptionHistoryResponse(BaseModel):
    history: list[PDVRedemptionLine]
    total_redeemed: float
    count: int