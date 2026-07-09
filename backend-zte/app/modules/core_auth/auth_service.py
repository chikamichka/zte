from fastapi import HTTPException
from app.integration.odoo_api import odoo_client, TooManyAttemptsError
from app.core.security import create_access_token
from app.modules.core_auth.auth_schema import UserLoginResponse, UserProfileInfo


class AuthService:
    def __init__(self):
        self.client = odoo_client

    def register_global_user(self, name: str, phone: str, password: str) -> dict:
        try:
            return self.client.create_base_user(name, phone, password)
        except ValueError as e:
            raise HTTPException(status_code=400, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Erreur lors de l'inscription : {str(e)}")

    def login_global_user(self, username: str, password: str) -> UserLoginResponse:
        try:
            data = self.client.authenticate_global_user(username, password)
        except TooManyAttemptsError:
            raise HTTPException(status_code=429, detail="Trop de tentatives. Réessayez dans une minute.")
        except ValueError as e:
            raise HTTPException(status_code=401, detail=str(e))
        except RuntimeError as e:
            raise HTTPException(status_code=502, detail=str(e))

        token_payload = {
            "sub":        str(data["id"]),
            "id":         data["id"],
            "partner_id": data["partner_id"],
            "name":       data["name"],
            "services":   data["services"],
        }

        return UserLoginResponse(
            access_token=create_access_token(token_payload),
            user=UserProfileInfo(**data),
        )

    def get_profile(self, user_id: int) -> UserLoginResponse:
        """
        Relit le profil (et le statut des services) depuis Odoo pour l'utilisateur
        déjà connecté, ET émet un nouveau JWT à jour.

        Pourquoi réémettre un token ici : le token contient un snapshot de
        `services` au moment du login. Si l'admin approuve le PDV *après*
        le login, l'ancien token reste bloqué sur "pending" — l'app affiche
        "approved" (grâce à ce endpoint), mais chaque appel protégé par
        require_zte_pdv (qui lit le claim `services` du token, pas Odoo en
        direct) continue de recevoir 403. Réémettre le token à chaque appel
        de /me règle ça : l'app remplace son token stocké par celui-ci.
        """
        try:
            data = self.client.get_user_profile(user_id)
        except ValueError as e:
            raise HTTPException(status_code=404, detail=str(e))
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Erreur lors du chargement du profil : {str(e)}")

        token_payload = {
            "sub":        str(data["id"]),
            "id":         data["id"],
            "partner_id": data["partner_id"],
            "name":       data["name"],
            "services":   data["services"],
        }

        return UserLoginResponse(
            access_token=create_access_token(token_payload),
            user=UserProfileInfo(**data),
        )