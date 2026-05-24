from pydantic import BaseModel, Field

class IMEIClaimResponse(BaseModel):
    success: bool
    message: str
    imei: str
    product_name: str
    bonus_amount: float
    activated: bool
    status: str = Field(..., description="Statut de la réclamation ('claimed' ou 'pending')")
