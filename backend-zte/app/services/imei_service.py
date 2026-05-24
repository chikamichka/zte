import base64
from fastapi import UploadFile, HTTPException, status
from app.intergration.odoo_api import odoo_client
from app.schemas.imei_schema import IMEIClaimResponse

class IMEIService:
    def __init__(self):
        self.odoo_client = odoo_client

    async def claim_imei_bonus(self, imei: str, pdv_partner_id: int, warranty_photo: UploadFile) -> IMEIClaimResponse:
        # 1. Lire le fichier et l'encoder en base64
        try:
            file_content = await warranty_photo.read()
            if not file_content:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="La photo de garantie fournie est vide."
                )
            
            # Encoder en base64 pour Odoo (format chaîne de caractères)
            b64_photo = base64.b64encode(file_content).decode('utf-8')
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Impossible de lire le fichier de garantie : {str(e)}"
            )

        # 2. Appeler Odoo pour valider l'IMEI et enregistrer la réclamation
        try:
            result = self.odoo_client.verify_and_claim_imei(
                imei=imei,
                pdv_partner_id=pdv_partner_id,
                warranty_photo_b64=b64_photo
            )
            
            activated = result["activated"]
            status_text = result["status"]
            product_name = result["product_name"]
            bonus_amount = result["bonus_amount"]
            
            if activated:
                message = f"IMEI validé et activé ! Un bonus de {bonus_amount} DA pour le produit '{product_name}' a été attribué."
            else:
                message = f"IMEI validé mais non activé. La demande de bonus est enregistrée en attente d'activation pour '{product_name}'."
                
            return IMEIClaimResponse(
                success=True,
                message=message,
                imei=imei,
                product_name=product_name,
                bonus_amount=bonus_amount,
                activated=activated,
                status=status_text
            )
        except ValueError as e:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=str(e)
            )
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Erreur lors du traitement avec Odoo : {str(e)}"
            )
