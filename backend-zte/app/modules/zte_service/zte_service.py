import logging
from app.integration.odoo_api import odoo_client
from fastapi import HTTPException, status
from app.modules.zte_service.zte_schema import ZTEOnboardingResponse

logger = logging.getLogger(__name__)


class ZteService:
    def __init__(self):
        self.client = odoo_client

    def activate_zte_pdv(self, user_id: int, partner_id: int, store_name: str,
                          wilaya: str, address: str = None) -> ZTEOnboardingResponse:
        try:
            self.client.upgrade_to_zte_pdv(
                user_id=user_id,
                partner_id=partner_id,
                store_name=store_name,
                wilaya=wilaya,
                address=address,
            )
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                                 detail=f"Erreur lors de l'activation : {str(e)}")

        return ZTEOnboardingResponse(
            success=True,
            message="Demande d'activation ZTE envoyée. En attente de validation par l'administrateur."
        )

    def scan_imei(self, imei: str, pdv_user_id: int,
                  warranty_photo_b64: str,
                  warranty_filename: str | None = None) -> dict:
        try:
            return self.client.verify_and_claim_imei(
                imei=imei,
                pdv_user_id=pdv_user_id,
                warranty_photo_b64=warranty_photo_b64,
                warranty_filename=warranty_filename,
            )
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                                 detail=f"Erreur serveur lors du scan : {str(e)}")

    def get_imei_list(self, pdv_user_id: int, statut: str = None) -> dict:
        try:
            return self.client.get_pdv_imei_list(pdv_user_id, statut)
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    # ── Solde / Recharge ─────────────────────────────────────────────────

    def get_balance(self, pdv_user_id: int) -> dict:
        try:
            return self.client.get_pdv_balance(pdv_user_id)
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    def redeem_credit(self, pdv_user_id: int, operator: str,
                       phone: str, amount: float) -> dict:
        try:
            return self.client.redeem_credit(
                pdv_user_id=pdv_user_id,
                operator=operator,
                phone=phone,
                amount=amount,
            )
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                                 detail=f"Erreur serveur lors de la recharge : {str(e)}")

    def get_bonus_history(self, pdv_user_id: int) -> dict:
        try:
            return self.client.get_pdv_bonus_history(pdv_user_id)
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    def get_redemption_history(self, pdv_user_id: int) -> dict:
        try:
            return self.client.get_pdv_redemption_history(pdv_user_id)
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(e))

    def get_warranty(self, imei: str, pdv_user_id: int) -> dict:
        try:
            return self.client.get_imei_warranty(imei, pdv_user_id)
        except ValueError as e:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
        except Exception as e:
            logger.exception(f"Erreur inattendue lors de get_warranty(imei={imei}, pdv_user_id={pdv_user_id})")
            raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=str(e))