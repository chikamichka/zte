from fastapi import APIRouter, Body, Depends, Query, File, Form, UploadFile
from app.core.security import get_current_user, require_zte_pdv
from app.modules.zte_service.zte_schema import ZTEOnboardingRequest, ZTEOnboardingResponse, IMEIClaimResponse
from app.modules.zte_service.zte_service import ZteService,IMEIService
from app.modules.core_auth.auth_service import AuthService
router = APIRouter(tags=["Service ZTE - Points de Vente"])

@router.post("/activate", response_model=ZTEOnboardingResponse)
def activate_service(data: ZTEOnboardingRequest, current_user: dict = Depends(get_current_user), service: ZteService = Depends()):
    """ Activer le service ZTE (crée l'enregistrement zte.pdv et donne le groupe XML)"""
    service.activate_zte_pdv(
        user_id=current_user["id"], 
        partner_id=current_user["partner_id"], 
        wilaya=data.wilaya, 
        address=data.address
    )
@router.post("/scan", response_model=dict)
async def scan_imei(
    imei:    str = Body(...),
    photo:   str = Body(..., description="Photo garantie en base64"),
    current: dict = Depends(get_current_user),
    service: AuthService = Depends()
):
    """Scanner un IMEI et uploader la photo de garantie."""
    return service.odoo_client.verify_and_claim_imei(
        imei=imei,
        pdv_user_id=current["id"],
        warranty_photo_b64=photo
    )


@router.get("/imeis", response_model=dict)
async def mes_imeis(
    statut:  str | None = Query(None, description="pending | claimed | all"),  
    current: dict = Depends(get_current_user),
    service: AuthService = Depends()
):
    return service.get_imei_list(
        pdv_user_id=current["id"],
        statut=statut
    )


@router.post("/claim", response_model=IMEIClaimResponse)
async def claim_imei_bonus(
    imei: str = Form(..., description="Le code IMEI de l'appareil scanné"),
    warranty_photo: UploadFile = File(..., description="Photo de la garantie"),
    current_user: dict = Depends(get_current_user),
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
