from fastapi import APIRouter, Depends, File, Form, UploadFile
from app.core.security import get_current_pdv
from app.schemas.imei_schema import IMEIClaimResponse
from app.services.imei_service import IMEIService

router = APIRouter(prefix="/imei", tags=["IMEI Claims"])

@router.post("/claim", response_model=IMEIClaimResponse)
async def claim_imei_bonus(
    imei: str = Form(..., description="Le code IMEI de l'appareil scanné"),
    warranty_photo: UploadFile = File(..., description="Photo de la garantie"),
    current_user: dict = Depends(get_current_pdv),
    service: IMEIService = Depends()
):
    """
    Réclamer un bonus en scannant un IMEI et en téléchargeant la photo de la garantie.
    
    L'utilisateur connecté doit posséder le rôle PDV (authentifié via JWT).
    Si l'IMEI est actif dans Odoo, le bonus est immédiatement validé (claimed).
    Sinon, le bonus reste en attente d'activation (pending).
    """
    pdv_partner_id = current_user.get("partner_id")
    return await service.claim_imei_bonus(
        imei=imei,
        pdv_partner_id=pdv_partner_id,
        warranty_photo=warranty_photo
    )
