from app.integration.odoo_api import odoo_client
from fastapi import HTTPException, status,UploadFile
import base64
from app.modules.zte_service.zte_schema import IMEIClaimResponse
class ZteService:
    def __init__(self):
        self.client = odoo_client

    def activate_zte_pdv(self, user_id: int, partner_id: int, wilaya: str, address: str = None):
        # 1. Éviter les doublons dans ta table Odoo zte.pdv
        exists = self.client._call("zte.pdv", "search", [[("user_id", "=", user_id)]])
        if exists:
            raise HTTPException(status_code=400, detail="Vous avez déjà activé ou demandé ce service.")

        # 2. Mettre à jour les coordonnées du partenaire Odoo
        self.client._call("res.partner", "write", [[partner_id], {"city": wilaya, "street": address or ""}])
        
        # 3. Créer la ligne officielle dans zte.pdv (ce que tu m'as partagé)
        self.client._call("zte.pdv", "create", [{"user_id": user_id}])
        
        # 4. Assigner le groupe XML requis pour débloquer les droits
        group = self.client._call("ir.model.data", "check_object_reference", ["gestion_telephone_zte", "group_zte_pdv"])
        if group:
            self.client._call("res.users", "write", [[user_id], {"groups_id": [(4, group[1])]}])
            
        return True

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
     