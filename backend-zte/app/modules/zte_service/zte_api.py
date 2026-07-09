from fastapi import APIRouter, Body, Depends, Query
from app.core.security import get_current_user, require_zte_pdv
from app.modules.zte_service.zte_schema import (
    ZTEOnboardingRequest, ZTEOnboardingResponse,
    PDVRedeemRequest, PDVRedeemResponse,
    PDVBonusHistoryResponse, PDVRedemptionHistoryResponse,
)
from app.modules.zte_service.zte_service import ZteService

router = APIRouter(tags=["Service ZTE - Points de Vente"])


@router.post("/activate", response_model=ZTEOnboardingResponse)
def activate_service(
    data: ZTEOnboardingRequest,
    current_user: dict = Depends(get_current_user),   # pas encore approuvé -> get_current_user, pas require_zte_pdv
    service: ZteService = Depends(),
):
    """Demander l'activation du service ZTE (crée la fiche zte.pdv, en attente de validation admin)."""
    return service.activate_zte_pdv(
        user_id=current_user["id"],
        partner_id=current_user["partner_id"],
        store_name=data.store_name or current_user.get("name"),
        wilaya=data.wilaya,
        address=data.address,
    )


@router.post("/scan", response_model=dict)
async def scan_imei(
    imei:    str = Body(...),
    photo:   str = Body(..., description="Photo garantie en base64"),
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Scanner un IMEI et uploader la photo de garantie."""
    return service.scan_imei(
        imei=imei,
        pdv_user_id=current["id"],
        warranty_photo_b64=photo,
    )


@router.get("/imeis", response_model=dict)
async def mes_imeis(
    statut:  str | None = Query(None, description="pending | claimed | all"),
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    return service.get_imei_list(
        pdv_user_id=current["id"],
        statut=statut,
    )


# ── Solde / Recharge ─────────────────────────────────────────────────────

@router.get("/balance", response_model=dict)
async def get_pdv_balance(
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Solde disponible du PDV (bonus gagné - crédit déjà rechargé)."""
    return service.get_balance(pdv_user_id=current["id"])


@router.post("/redeem", response_model=PDVRedeemResponse)
async def redeem_credit(
    redeem_data: PDVRedeemRequest,
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Recharge opérateur : débite le solde du PDV connecté."""
    return service.redeem_credit(
        pdv_user_id=current["id"],
        operator=redeem_data.operator,
        phone=redeem_data.phone,
        amount=redeem_data.amount,
    )


@router.get("/bonus-history", response_model=PDVBonusHistoryResponse)
async def get_pdv_bonus_history(
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Historique des bonus crédités (un par IMEI activé)."""
    return service.get_bonus_history(pdv_user_id=current["id"])


@router.get("/redemption-history", response_model=PDVRedemptionHistoryResponse)
async def get_pdv_redemption_history(
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Historique des recharges effectuées (débits du solde)."""
    return service.get_redemption_history(pdv_user_id=current["id"])


@router.get("/imeis/{imei}/warranty", response_model=dict)
async def get_imei_warranty(
    imei: str,
    current: dict = Depends(require_zte_pdv),
    service: ZteService = Depends(),
):
    """Récupérer la photo de garantie d'un IMEI spécifique scanné par ce PDV."""
    return service.get_warranty(imei=imei, pdv_user_id=current["id"])