import requests
import time
from datetime import datetime
from app.core.config import settings
import logging
import urllib3

# Désactiver les avertissements SSL pour les certificats auto-signés
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

logger = logging.getLogger(__name__)


class TooManyAttemptsError(Exception):
    """Exception levée quand il y a trop de tentatives de connexion."""
    pass


class OdooClient:
    def __init__(self):
        self.url = settings.URL.rstrip('/')
        self.db = settings.DB
        self.user = settings.USER
        self.password = settings.PASSWORD
        self.jsonrpc_url = f"{self.url}/jsonrpc"
        self.uid = None

        # Pour le rate limiting (basique, en mémoire)
        self._attempts = {}  # {username: [timestamp1, timestamp2, ...]}

    # ─────────────────────────────────────────────
    # AUTHENTIFICATION SYSTÈME
    # ─────────────────────────────────────────────
    def authenticate(self):
        """Authentifie l'utilisateur système auprès d'Odoo pour récupérer son UID."""
        payload = {
            "jsonrpc": "2.0",
            "method": "call",
            "params": {
                "service": "common",
                "method": "authenticate",
                "args": [self.db, self.user, self.password, {}]
            },
            "id": 1
        }
        try:
            response = requests.post(self.jsonrpc_url, json=payload, verify=False, timeout=10)
            response.raise_for_status()
            result = response.json().get('result')
            if not result:
                logger.error(f"Odoo Authentication failed for user {self.user} on DB {self.db}")
                self.uid = None
            else:
                self.uid = result
                logger.info(f"Odoo Authenticated successfully. UID: {self.uid}")
        except Exception as e:
            logger.error(f"Odoo Authentication network error: {e}")
            self.uid = None

    def _call(self, model, method, args, kwargs=None):
        if self.uid is None:
            self.authenticate()
            if self.uid is None:
                raise Exception("Odoo connection is not authenticated.")

        if kwargs is None:
            kwargs = {}
        payload = {
            "jsonrpc": "2.0",
            "method": "call",
            "params": {
                "service": "object",
                "method": "execute_kw",
                "args": [self.db, self.uid, self.password, model, method, args, kwargs]
            },
            "id": 2
        }
        response = requests.post(self.jsonrpc_url, json=payload, verify=False, timeout=10)
        response.raise_for_status()
        result = response.json()
        if "error" in result:
            # Log the FULL Odoo traceback server-side (uvicorn console),
            # not just the truncated message that reaches the client.
            error_data = result["error"].get("data", {})
            full_debug = error_data.get("debug", "")
            logger.error(
                f"Odoo error on {model}.{method}:\n"
                f"message={result['error'].get('message')}\n"
                f"name={error_data.get('name')}\n"
                f"--- FULL TRACEBACK ---\n{full_debug}\n"
                f"--- END TRACEBACK ---"
            )
            raise Exception(result["error"])
        return result.get("result")

    # ─────────────────────────────────────────────
    # RATE LIMITING
    # ─────────────────────────────────────────────
    def _is_rate_limited(self, username: str) -> bool:
        """Vérifie si un utilisateur a fait trop de tentatives (max 5 en 1 minute)."""
        now = time.time()
        if username not in self._attempts:
            self._attempts[username] = []

        self._attempts[username] = [t for t in self._attempts[username] if now - t < 60]

        if len(self._attempts[username]) >= 5:
            return True

        self._attempts[username].append(now)
        return False

    # ─────────────────────────────────────────────
    # GROUPES ODOO
    # ─────────────────────────────────────────────
    def get_group_id_by_xml_id(self, xml_id: str) -> int | None:
        if "." not in xml_id:
            logger.error(f"Format XML ID invalide : {xml_id}")
            return None

        module, name = xml_id.split(".", 1)
        logger.info(f"Recherche groupe — module: '{module}', name: '{name}'")

        try:
            records = self._call(
                "ir.model.data", "search_read",
                [[["module", "=", module], ["name", "=", name], ["model", "=", "res.groups"]]],
                {"fields": ["res_id"], "limit": 1}
            )
            logger.info(f"Résultat ir.model.data : {records}")
            if records:
                return records[0].get("res_id")
        except Exception as e:
            logger.error(f"Erreur lors de la récupération du XML ID {xml_id}: {e}")

        return None

    # ─────────────────────────────────────────────
    # RÉSOLUTION zte.pdv depuis res.users
    # ─────────────────────────────────────────────
    def _get_or_create_pdv_id(self, res_users_id: int) -> int:
        """
        product.imei.pdv_id pointe vers zte.pdv (pas res.users directement).
        Cette méthode retrouve (ou crée) la fiche zte.pdv correspondant à
        l'utilisateur PDV connecté, et retourne son ID — celui à utiliser
        pour tout write/domain sur product.imei.pdv_id.
        """
        records = self._call(
            "zte.pdv", "search_read",
            [[["user_id", "=", res_users_id]]],
            {"fields": ["id"], "limit": 1}
        )
        if records:
            return records[0]["id"]

        # Auto-création, comme le fait déjà product_imei.py côté activation
        zte_pdv_id = self._call("zte.pdv", "create", [{"user_id": res_users_id}])
        logger.info(f"Fiche zte.pdv créée automatiquement pour res.users={res_users_id}")
        return zte_pdv_id

    # ─────────────────────────────────────────────
    # CRÉATION COMPTE PDV
    # ─────────────────────────────────────────────
    def create_pdv_user(self, name: str, email: str, password: str,
                    phone: str = None, address: str = None,
                    wilaya: str = None) -> dict:
        """
        Crée un utilisateur PDV + sa fiche zte.pdv.
        Compte inactif (active=False) — en attente de validation admin.
        """
        # 0. Vérifier si l'email existe déjà (actif ou archivé)
        domain = [
            "&",
            "|", ["active", "=", True], ["active", "=", False],
            "|", ["login", "=", email], ["email", "=", email]
        ]
        existing_users = self._call("res.users", "search", [domain])
        if existing_users:
            raise Exception(f"Un compte avec l'email {email} existe déjà.")

        # 1. Créer le partenaire
        partner_vals = {
            "name":         name,
            "email":        email,
            "phone":        phone,
            "street":       address,
            "city":         wilaya,
            "company_type": "person"
        }
        partner_id = self._call("res.partner", "create", [partner_vals])

        # 2. Récupérer le groupe PDV
        pdv_group_id = self.get_group_id_by_xml_id(settings.POS_GROUP_XML_ID)
        if not pdv_group_id:
            self._call("res.partner", "unlink", [[partner_id]])
            raise Exception(f"Groupe PDV introuvable : {settings.POS_GROUP_XML_ID}")

        # 3. Créer le res.users — inactif
        user_vals = {
            "name":       name,
            "login":      email,
            "email":      email,
            "partner_id": partner_id,
            "password":   password,
            "active":     False,
            "groups_id":  [(6, 0, [pdv_group_id])]
        }
        try:
            user_id = self._call(
                "res.users", "create", [user_vals],
                {"context": {"no_reset_password": True}}
            )
        except Exception as e:
            self._call("res.partner", "unlink", [[partner_id]])
            raise Exception(f"Erreur création utilisateur: {str(e)}")

        # 4. Créer la fiche zte.pdv liée
        try:
            zte_pdv_id = self._call("zte.pdv", "create", [{"user_id": user_id}])
        except Exception as e:
            # Rollback user + partner
            self._call("res.users", "unlink", [[user_id]])
            self._call("res.partner", "unlink", [[partner_id]])
            raise Exception(f"Erreur création fiche PDV: {str(e)}")

        logger.info(f"PDV créé : user_id={user_id}, zte_pdv_id={zte_pdv_id}, inactif")
        return {"user_id": user_id, "zte_pdv_id": zte_pdv_id}

    # ─────────────────────────────────────────────
    # AUTHENTIFICATION PDV
    # ─────────────────────────────────────────────
    def authenticate_user_pdv(self, username: str, password: str) -> dict | None:
        """
        Authentifie un PDV.
        Vérifie : credentials valides + groupe PDV + compte actif.
        """
        if self._is_rate_limited(username):
            raise TooManyAttemptsError("Trop de tentatives")

        payload = {
            "jsonrpc": "2.0", "method": "call",
            "params": {
                "service": "common", "method": "authenticate",
                "args": [self.db, username, password, {}]
            },
            "id": 3
        }

        try:
            response = requests.post(self.jsonrpc_url, json=payload, verify=False, timeout=10)
            response.raise_for_status()
            user_uid = response.json().get("result")

            if not user_uid:
                raise ValueError("Identifiants invalides.")

            user_data = self._call(
                "res.users", "read",
                [[user_uid]],
                {"fields": ["name", "login", "active", "partner_id", "groups_id"]}
            )
            if not user_data:
                raise ValueError("Impossible de lire les informations de l'utilisateur.")

            user = user_data[0]

            # Vérifier groupe PDV
            pdv_group_id = self.get_group_id_by_xml_id(settings.POS_GROUP_XML_ID)
            if not pdv_group_id:
                raise ValueError(f"Groupe PDV introuvable (XML ID: {settings.POS_GROUP_XML_ID})")
            if pdv_group_id not in user.get("groups_id", []):
                raise ValueError(
                    f"Accès refusé : le groupe PDV est requis. "
                    f"(ID groupe attendu: {pdv_group_id}, groupes de l'utilisateur: {user.get('groups_id', [])})"
                )

            # Lire wilaya depuis le partner
            partner_id = user["partner_id"][0] if isinstance(user["partner_id"], list) else user["partner_id"]
            partner = self._call(
                "res.partner", "read",
                [[partner_id]],
                {"fields": ["city","phone"]}
            )
            wilaya = partner[0].get("city") or None
            phone = partner[0].get("phone") or None

            return {
                "id":         user["id"],
                "name":       user["name"],
                "username":   user["login"],
                "partner_id": partner_id,
                "wilaya":     wilaya,
                "phone":      phone,
                "type":       "pdv"
            }

        except (TooManyAttemptsError, ValueError):
            raise
        except Exception as e:
            logger.error(f"Erreur auth PDV : {e}", exc_info=True)
            raise ValueError(f"Erreur serveur lors de l'authentification : {str(e)}")

    # ─────────────────────────────────────────────
    # SCAN IMEI
    # ─────────────────────────────────────────────
    def verify_and_claim_imei(self, imei: str, pdv_user_id: int,
                               warranty_photo_b64: str,
                               warranty_filename: str | None = None) -> dict:

        """
        Scan IMEI par un PDV :
        - Cherche par IMEI1 OU IMEI2 (même téléphone, même enregistrement)
        - Vérifie que le téléphone n'est pas déjà réclamé
        - Associe au PDV (résolution res.users → zte.pdv), enregistre la
          garantie (image ou document) et la date de scan
        - Met le statut à 'scanne_pdv'
        - Retourne produit + bonus + statut activation
        Le mécanisme de bonus différé (si is_active=False) est géré côté Odoo
        via une action automatisée dans le module gestion_telephone_zte.
        """
        # 1. Chercher l'enregistrement par imei1 OU imei2
        domain = [
            "|",
            [settings.IMEI_FIELD, "=", imei],
            [settings.IMEI2_FIELD, "=", imei]
        ]
        records = self._call(
            settings.IMEI_MODEL,
            "search_read",
            [domain],
            {"fields": [
                "id",
                settings.IMEI_FIELD,
                settings.IMEI2_FIELD,
                "product_id",
                settings.IMEI_PDV_FIELD,
                settings.IMEI_ACTIVATED_FIELD,
                settings.IMEI_BONUS_STATUS_FIELD,
            ]}
        )
        if not records:
            raise ValueError("IMEI invalide ou inconnu dans le système.")

        record  = records[0]
        imei_id = record["id"]
        imei1   = record.get(settings.IMEI_FIELD, "")
        imei2   = record.get(settings.IMEI2_FIELD, "")

        # 2. Résoudre la fiche zte.pdv du PDV connecté, puis vérifier que ce
        #    téléphone n'est pas déjà scanné (product.imei.pdv_id pointe
        #    vers zte.pdv, PAS vers res.users — d'où la résolution ici).
        pdv_id = self._get_or_create_pdv_id(pdv_user_id)

        existing_pdv = record.get(settings.IMEI_PDV_FIELD)
        if existing_pdv:
            existing_id = existing_pdv[0] if isinstance(existing_pdv, list) else existing_pdv
            if existing_id == pdv_id:
                raise ValueError("Vous avez déjà scanné ce téléphone.")
            raise ValueError("Ce téléphone a déjà été scanné par un autre Point de Vente.")

        # 3. Récupérer infos produit + montant du bonus
        product_name  = ""
        bonus_amount  = 0.0
        product_field = record.get("product_id")
        if product_field and isinstance(product_field, list):
            product_name = product_field[1]
            prod = self._call(
                "product.template", "read",
                [[product_field[0]]],
                {"fields": [settings.PRODUCT_BONUS_FIELD]}
            )
            if prod:
                bonus_amount = prod[0].get(settings.PRODUCT_BONUS_FIELD) or 0.0

        # 4. Statut selon activation actuelle
        is_activated = bool(record.get(settings.IMEI_ACTIVATED_FIELD))
        now_str      = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")

        # 5. Mettre à jour l'IMEI dans Odoo
        write_vals = {
            settings.IMEI_PDV_FIELD:       pdv_id,
            settings.IMEI_WARRANTY_FIELD:  warranty_photo_b64,
            settings.IMEI_DATE_SCAN_FIELD: now_str,
            "status":                      "scanne_pdv",
        }
        if warranty_filename:
            write_vals[settings.IMEI_WARRANTY_FILENAME_FIELD] = warranty_filename

        self._call(settings.IMEI_MODEL, "write", [[imei_id], write_vals])

        logger.info(
            f"IMEI scanné : id={imei_id} imei1={imei1} imei2={imei2} "
            f"pdv_user={pdv_user_id} (zte.pdv={pdv_id}) activé={is_activated} "
            f"bonus={bonus_amount} DA garantie={warranty_filename or 'sans nom'}"
        )

        return {
            "imei":         imei1,
            "imei2":        imei2,
            "product_name": product_name,
            "bonus_amount": bonus_amount,
            "activated":    is_activated,
            "status":       "claimed" if is_activated else "pending",
            "date_scan":    now_str,
        }

    # ─────────────────────────────────────────────
    # LISTE IMEI D'UN PDV
    # ─────────────────────────────────────────────
    def get_pdv_imei_list(self, pdv_user_id: int, statut: str = None) -> dict:
        """
        Récupère tous les IMEI scannés par un PDV.
        Filtre optionnel : pending (non activé) / claimed (activé) / all (défaut)
        """
        pdv_id = self._get_or_create_pdv_id(pdv_user_id)
        domain = [[settings.IMEI_PDV_FIELD, "=", pdv_id]]

        if statut == "pending":
            domain.append([settings.IMEI_ACTIVATED_FIELD, "=", False])
        elif statut == "claimed":
            domain.append([settings.IMEI_ACTIVATED_FIELD, "=", True])

        records = self._call(
            settings.IMEI_MODEL,
            "search_read",
            [domain],
            {"fields": [
                settings.IMEI_FIELD,
                settings.IMEI2_FIELD,
                "product_id",
                settings.IMEI_ACTIVATED_FIELD,
                settings.IMEI_BONUS_STATUS_FIELD,
                settings.IMEI_DATE_SCAN_FIELD,
            ]}
        )

        result      = []
        total_bonus = 0.0

        for r in records:
            # Récupérer le bonus depuis product.template
            bonus        = 0.0
            product_name = ""
            product_field = r.get("product_id")
            if product_field and isinstance(product_field, list):
                product_name = product_field[1]
                prod = self._call(
                    "product.template", "read",
                    [[product_field[0]]],
                    {"fields": [settings.PRODUCT_BONUS_FIELD]}
                )
                if prod:
                    bonus = prod[0].get(settings.PRODUCT_BONUS_FIELD) or 0.0

            activated = bool(r.get(settings.IMEI_ACTIVATED_FIELD))
            if activated:
                total_bonus += bonus

            result.append({
                "imei":         r.get(settings.IMEI_FIELD),
                "imei2":        r.get(settings.IMEI2_FIELD),
                "product_name": product_name,
                "activated":    activated,
                "status":       r.get(settings.IMEI_BONUS_STATUS_FIELD),
                "bonus_amount": bonus,
                "date_scan":    str(r.get(settings.IMEI_DATE_SCAN_FIELD) or ""),
            })

        return {"imeis": result, "total_bonus": total_bonus, "count": len(result)}

    # ─────────────────────────────────────────────
    # SOLDE / RECHARGE (crédit gagné - crédit dépensé)
    # ─────────────────────────────────────────────
    # bonus_total est déjà tenu à jour côté Odoo par ZtePdv.add_bonus(),
    # appelé automatiquement depuis product.imei.write() lors de
    # l'activation. On ne le recalcule donc jamais ici — on le lit tel
    # quel, et on gère uniquement le côté "dépensé" (credit_redeemed).
    def get_pdv_balance(self, pdv_user_id: int) -> dict:
        """
        Lit le solde du PDV directement sur sa fiche zte.pdv.
        C'est la source de vérité unique : le backend (pas le téléphone
        du vendeur) décide du solde restant.
        """
        pdv_id  = self._get_or_create_pdv_id(pdv_user_id)
        records = self._call(
            "zte.pdv", "read",
            [[pdv_id]],
            {"fields": ["bonus_total", "credit_redeemed", "credit_balance"]}
        )
        if not records:
            raise ValueError("Fiche PDV introuvable.")

        rec = records[0]
        return {
            "earned_total":   rec.get("bonus_total") or 0.0,
            "redeemed_total": rec.get("credit_redeemed") or 0.0,
            "balance":        rec.get("credit_balance") or 0.0,
        }

    def redeem_credit(self, pdv_user_id: int, operator: str,
                       phone: str, amount: float) -> dict:
        """
        Débite le solde du PDV pour une recharge opérateur :
        - vérifie le solde actuel (credit_balance)
        - crée une ligne d'historique zte.pdv.redemption (traçabilité)
        - incrémente credit_redeemed, ce qui recalcule automatiquement
          credit_balance côté Odoo (champ compute stocké)
        """
        if amount <= 0:
            raise ValueError("Le montant doit être positif.")

        pdv_id       = self._get_or_create_pdv_id(pdv_user_id)
        balance_info = self.get_pdv_balance(pdv_user_id)

        if amount > balance_info["balance"]:
            raise ValueError("Solde insuffisant pour cette recharge.")

        now_str = datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S")

        # 1. Historique (traçabilité, jamais modifié après coup)
        self._call(
            "zte.pdv.redemption", "create", [{
                "pdv_id":   pdv_id,
                "operator": operator,
                "phone":    phone,
                "amount":   amount,
                "date":     now_str,
            }]
        )

        # 2. Débit du solde : on écrit le nouveau total dépensé, Odoo
        #    recalcule credit_balance tout seul (compute dépendant, store=True)
        new_redeemed = balance_info["redeemed_total"] + amount
        self._call(
            "zte.pdv", "write",
            [[pdv_id], {"credit_redeemed": new_redeemed}]
        )

        new_balance = balance_info["earned_total"] - new_redeemed
        logger.info(
            f"Recharge : pdv={pdv_id} operateur={operator} telephone={phone} "
            f"montant={amount} nouveau_solde={new_balance}"
        )
        return {"new_balance": new_balance}
    
    def get_pdv_bonus_history(self, pdv_user_id: int) -> dict:
        """
        Historique des bonus crédités à ce PDV (une ligne par IMEI activé).
        Lu depuis zte.pdv.bonus.line, triée du plus récent au plus ancien.
        """
        pdv_id = self._get_or_create_pdv_id(pdv_user_id)

        records = self._call(
            "zte.pdv.bonus.line", "search_read",
            [[["pdv_id", "=", pdv_id]]],
            {
                "fields": ["date", "imei_id", "product_id", "bonus_amount"],
                "order": "date desc",
            }
        )

        history = []
        total = 0.0
        for r in records:
            imei_field = r.get("imei_id")
            product_field = r.get("product_id")
            amount = r.get("bonus_amount") or 0.0
            total += amount
            history.append({
                "date":         str(r.get("date") or ""),
                "imei":         imei_field[1] if isinstance(imei_field, list) else None,
                "product_name": product_field[1] if isinstance(product_field, list) else "",
                "bonus_amount": amount,
            })

        return {"history": history, "total_bonus": total, "count": len(history)}
    
    def get_pdv_redemption_history(self, pdv_user_id: int) -> dict:
     """
     Historique des recharges (rédemptions) faites par ce PDV.
     Lu depuis zte.pdv.redemption, triée du plus récent au plus ancien.
     """
     pdv_id = self._get_or_create_pdv_id(pdv_user_id)

     records = self._call(
        "zte.pdv.redemption", "search_read",
        [[["pdv_id", "=", pdv_id]]],
        {
            "fields": ["date", "operator", "phone", "amount"],
            "order": "date desc",
        }
     )

     history = []
     total = 0.0
     for r in records:
        amount = r.get("amount") or 0.0
        total += amount
        history.append({
            "date":     str(r.get("date") or ""),
            "operator": r.get("operator") or "",
            "phone":    r.get("phone") or "",
            "amount":   amount,
        })

     return {"history": history, "total_redeemed": total, "count": len(history)}
    
    def get_imei_warranty(self, imei: str, pdv_user_id: int) -> dict:
     """Récupère la photo de garantie d'un IMEI pour le PDV connecté."""
     pdv_id = self._get_or_create_pdv_id(pdv_user_id)
     domain = [
        "&",
        [settings.IMEI_PDV_FIELD, "=", pdv_id],
        "|", [settings.IMEI_FIELD, "=", imei], [settings.IMEI2_FIELD, "=", imei]
     ]
     records = self._call(
        settings.IMEI_MODEL, "search_read", [domain],
        {"fields": [settings.IMEI_WARRANTY_FIELD, settings.IMEI_WARRANTY_FILENAME_FIELD], "limit": 1}
     )
     if not records or not records[0].get(settings.IMEI_WARRANTY_FIELD):
         raise ValueError("Aucune photo de garantie trouvée pour cet IMEI.")
        
     return {
        "photo_base64": records[0][settings.IMEI_WARRANTY_FIELD],
        "filename": records[0].get(settings.IMEI_WARRANTY_FILENAME_FIELD) or "garantie.png"
     }


# Global instance of OdooClient (Singleton pattern)
odoo_client = OdooClient()