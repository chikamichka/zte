from app.intergration.odoo_api import odoo_client, TooManyAttemptsError
from app.core.security import create_access_token
from app.schemas.pdv_schema import (
    PDVRegisterRequest, PDVRegisterResponse,
    PDVLoginRequest, PDVLoginResponse, PDVUserInfo,
    PDVUpgradeResponse
)
from fastapi import HTTPException, status

class PDVAuthService:
    def __init__(self):
        self.odoo_client = odoo_client

    def register(self, reg_data: PDVRegisterRequest) -> PDVRegisterResponse:
        try:
            result = self.odoo_client.create_pdv_user(
                name=reg_data.name,
                email=reg_data.email,
                password=reg_data.password,
                phone=reg_data.phone,
                address=reg_data.address,
                wilaya=reg_data.wilaya,
            )
            return PDVRegisterResponse(
                success=True,
                user_id=result["user_id"],
                message="Compte PDV créé avec succès."
            )
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Erreur lors de la création du compte : {str(e)}"
            )

    def login(self, login_data: PDVLoginRequest) -> PDVLoginResponse:
        try:
            user_info = self.odoo_client.authenticate_user_pdv(
                login_data.username,
                login_data.password
            )
        except TooManyAttemptsError:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="Trop de tentatives de connexion. Veuillez réessayer plus tard."
            )
        except ValueError as e:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail=str(e),
                headers={"WWW-Authenticate": "Bearer"},
            )

        if not user_info:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Identifiants invalides ou accès non autorisé (Le groupe PDV est requis)",
                headers={"WWW-Authenticate": "Bearer"},
            )

        # Créer le token JWT avec les infos de l'utilisateur PDV
        token_data = {
            "sub": user_info["username"],
            "id": user_info["id"],
            "partner_id": user_info["partner_id"],
            "type": user_info["type"]
        }

        access_token = create_access_token(data=token_data)

        return PDVLoginResponse(
            access_token=access_token,
            user=PDVUserInfo(**user_info)
        )

    def upgrade_to_pdv(self, user_id: int) -> PDVUpgradeResponse:
        success = self.odoo_client.upgrade_user_to_pdv(user_id)
        if not success:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Impossible de mettre à niveau l'utilisateur. Vérifiez que l'utilisateur existe."
            )
        return PDVUpgradeResponse(
            success=True,
            message="Utilisateur mis à niveau avec succès. Le groupe PDV lui a été attribué."
        )

    def scan_imei(self, imei: str, pdv_user_id: int,
                  warranty_photo_b64: str,
                  warranty_filename: str | None = None) -> dict:
        try:
            return self.odoo_client.verify_and_claim_imei(
                imei=imei,
                pdv_user_id=pdv_user_id,
                warranty_photo_b64=warranty_photo_b64,
                warranty_filename=warranty_filename,
            )
        except ValueError as e:
            # Expected, user-facing errors: invalid IMEI, already claimed
            # by this or another PDV, etc.
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=str(e)
            )
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Erreur serveur lors du scan : {str(e)}"
            )

    def get_imei_list(self, pdv_user_id: int,
                      statut: str = None) -> dict:
        try:
            return self.odoo_client.get_pdv_imei_list(pdv_user_id, statut)
        except Exception as e:
            raise HTTPException(status_code=400, detail=str(e))

    # ── Solde / Recharge ─────────────────────────────────────────────────

    def get_balance(self, pdv_user_id: int) -> dict:
        try:
            return self.odoo_client.get_pdv_balance(pdv_user_id)
        except ValueError as e:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=str(e)
            )
        except Exception as e:
            raise HTTPException(status_code=400, detail=str(e))

    def redeem_credit(self, pdv_user_id: int, operator: str,
                       phone: str, amount: float) -> dict:
        try:
            return self.odoo_client.redeem_credit(
                pdv_user_id=pdv_user_id,
                operator=operator,
                phone=phone,
                amount=amount,
            )
        except ValueError as e:
            # solde insuffisant, montant invalide, etc.
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=str(e)
            )
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Erreur serveur lors de la recharge : {str(e)}"
            )
        
    def get_bonus_history(self, pdv_user_id: int) -> dict:
        try:
            return self.odoo_client.get_pdv_bonus_history(pdv_user_id)
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=400, detail=str(e))
        
    def get_redemption_history(self, pdv_user_id: int) -> dict:
     try:
        return self.odoo_client.get_pdv_redemption_history(pdv_user_id)
     except ValueError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
     except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))
     
    def get_warranty(self, imei: str, pdv_user_id: int) -> dict:
     try:
        return self.odoo_client.get_imei_warranty(imei, pdv_user_id)
     except ValueError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
     except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))