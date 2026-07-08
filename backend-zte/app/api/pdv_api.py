# app/routes/pdv_routes.py
from fastapi import APIRouter, Body, Depends, Query
from fastapi.security import OAuth2PasswordRequestForm
from app.core.security import get_current_pdv  # ton middleware JWT
from app.services.pdv_service import PDVAuthService
from app.schemas.pdv_schema import (
    PDVRegisterRequest, PDVRegisterResponse,
    PDVLoginRequest, PDVLoginResponse,
    PDVRedeemRequest, PDVRedeemResponse,PDVBonusHistoryResponse,PDVRedemptionHistoryResponse
)
router = APIRouter(prefix="/pdv", tags=["PDV"])

@router.post("/register", response_model=PDVRegisterResponse,
             status_code=201)
async def register_pdv(reg_data: PDVRegisterRequest,
                       service: PDVAuthService = Depends()):
    """Inscription PDV — compte inactif jusqu'à validation admin."""
    return service.register(reg_data)


@router.post("/login", response_model=PDVLoginResponse)
async def login_pdv(form_data: OAuth2PasswordRequestForm = Depends(),
                    service: PDVAuthService = Depends()):
    login_data = PDVLoginRequest(username=form_data.username,
                                 password=form_data.password)
    return service.login(login_data)


@router.post("/scan", response_model=dict)
async def scan_imei(
    imei:           str = Body(...),
    photo:          str = Body(..., description="Photo/document garantie en base64"),
    photo_filename: str | None = Body(None, description="Nom original du fichier (ex: garantie.pdf)"),
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    """Scanner un IMEI et uploader la garantie (photo ou document)."""
    return service.scan_imei(
        imei=imei,
        pdv_user_id=current["id"],
        warranty_photo_b64=photo,
        warranty_filename=photo_filename,
    )


@router.get("/imeis", response_model=dict)
async def mes_imeis(
    statut:  str | None = Query(None, description="pending | claimed | all"),  # ← syntaxe Python 3.11
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    return service.get_imei_list(
        pdv_user_id=current["id"],
        statut=statut
    )


# ── Solde / Recharge ─────────────────────────────────────────────────────

@router.get("/balance", response_model=dict)
async def get_pdv_balance(
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    """Solde disponible du PDV (bonus gagné - crédit déjà rechargé)."""
    return service.get_balance(pdv_user_id=current["id"])


@router.post("/redeem", response_model=PDVRedeemResponse)
async def redeem_credit(
    redeem_data: PDVRedeemRequest,
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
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
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    """Historique des bonus crédités (un par IMEI activé)."""
    return service.get_bonus_history(pdv_user_id=current["id"])


@router.get("/redemption-history", response_model=PDVRedemptionHistoryResponse)
async def get_pdv_redemption_history(
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    """Historique des recharges effectuées (débits du solde)."""
    return service.get_redemption_history(pdv_user_id=current["id"])

@router.get("/imeis/{imei}/warranty", response_model=dict)
async def get_imei_warranty(
    imei: str,
    current: dict = Depends(get_current_pdv),
    service: PDVAuthService = Depends()
):
    """Récupérer la photo de garantie d'un IMEI spécifique scanné par ce PDV."""
    return service.get_warranty(imei=imei, pdv_user_id=current["id"])