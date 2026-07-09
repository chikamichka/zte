import requests
from fastapi import HTTPException
from app.integration.odoo_api import odoo_client, TooManyAttemptsError
from app.core.security import create_access_token
from app.modules.core_auth.auth_schema import  UserLoginResponse, UserProfileInfo

class AuthService:
    def __init__(self):
        self.client = odoo_client

    def register_global_user(self, name: str, phone: str, password: str) -> dict:
        self.client.authenticate()
        existing = self.client._call("res.users", "search", [[("login", "=", phone)]])
        if existing:
            raise HTTPException(status_code=400, detail="Ce numéro de téléphone est déjà enregistré.")

        partner_id = self.client._call("res.partner", "create", [{"name": name, "phone": phone}])
        
        portal_group = self.client._call("ir.model.data", "check_object_reference", ["base", "group_portal"])
        portal_group_id = portal_group[1] if portal_group else None

        user_id = self.client._call("res.users", "create", [{
            "name": name, "login": phone, "partner_id": partner_id, "password": password, "active": True,
            "groups_id": [(6, 0, [portal_group_id])] if portal_group_id else []
        }])
        return {"user_id": user_id}

    def login_global_user(self, username: str, password: str) -> UserLoginResponse:
        if self.client._is_rate_limited(username):
            raise HTTPException(status_code=429, detail="Trop de tentatives.")

        payload = {"jsonrpc": "2.0", "method": "call", "params": {"service": "common", "method": "authenticate", "args": [self.client.db, username, password, {}]}, "id": 3}
        uid = requests.post(self.client.jsonrpc_url, json=payload, verify=False).json().get("result")

        if not uid:
            self.client._record_attempt(username)
            raise HTTPException(status_code=401, detail="Numéro ou mot de passe incorrect.")

        user_info = self.client._call("res.users", "read", [[uid], ["name", "login", "partner_id", "groups_id"]])[0]
        partner_id = user_info["partner_id"][0]
        groups_ids = user_info.get("groups_id", [])

        # --- Détection Dynamique Multi-services ---
        services = []
        
        # Service ZTE
        zte_group = self.client._call("ir.model.data", "check_object_reference", ["gestion_telephone_zte", "group_zte_pdv"])
        zte_group_id = zte_group[1] if zte_group else None

        if zte_group_id and zte_group_id in groups_ids:
            pdv_record = self.client._call("zte.pdv", "search", [[("user_id", "=", uid)]])
            services.append({"code": "ZTE", "status": "approved" if pdv_record else "pending"})
        else:
            services.append({"code": "ZTE", "status": "not_activated"})

        # ICI : Tu ajouteras tes futurs blocs 'if' pour tes autres services !

        token_payload = {"sub": str(uid), "id": uid, "partner_id": partner_id, "name": user_info["name"], "services": services}
        
        return UserLoginResponse(
            access_token=create_access_token(token_payload),
            user=UserProfileInfo(id=uid, name=user_info["name"], username=user_info["login"], partner_id=partner_id, services=services)
        )