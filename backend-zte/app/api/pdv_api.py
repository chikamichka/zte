# app/routes/pdv_routes.py
from fastapi import APIRouter, Body, Depends, Query
from fastapi.security import OAuth2PasswordRequestForm
from app.core.security import get_current_pdv  # ton middleware JWT
from app.services.pdv_service import PDVAuthService
from app.schemas.pdv_schema import (
    PDVRegisterRequest, PDVRegisterResponse,
    PDVLoginRequest, PDVLoginResponse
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