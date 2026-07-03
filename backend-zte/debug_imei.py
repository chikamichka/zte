from app.intergration.odoo_api import odoo_client
from app.core.config import settings

odoo_client.authenticate()

records = odoo_client._call(
    settings.IMEI_MODEL,
    "search_read",
    [[["imei2", "=", "867832080899998"]]],
    {"fields": ["imei1", "imei2", "pdv_id", "is_active", "status"]}
)
for r in records:
    print(repr(r))