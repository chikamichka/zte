from pydantic import Field
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    URL: str
    DB: str = Field(..., alias="DB_HOST")
    USER: str = Field(..., alias="DB_USER")
    PASSWORD: str = Field(..., alias="SECRET_KEY")
  
    
    # JWT
    JWT_SECRET_KEY: str
    JWT_ALGORITHM: str = "HS256"
    
    # Redis & Cache
    REDIS_URL: str = "redis://localhost:6379"
    CACHE_TTL_SECONDS: int = 3600
    
    # CORS
    CORS_ORIGINS: str = "http://localhost:3000"

    # Odoo Groups
    PORTAL_GROUP_XML_ID: str = "base.group_portal"
    POS_GROUP_XML_ID: str = "gestion_telephone_zte.group_zte_pdv"
    INTERNAL_USER_GROUP_XML_ID: str = "base.group_user"

    # Odoo IMEI & Claim Configuration
    IMEI_MODEL: str = "product.imei"
    IMEI_FIELD: str = "imei1"
    IMEI2_FIELD: str = "imei2"
    IMEI_PDV_FIELD: str = "pdv_id"
    IMEI_WARRANTY_FIELD: str = "image_garentie"
    IMEI_WARRANTY_FILENAME_FIELD: str = "image_garentie_filename"
    IMEI_ACTIVATED_FIELD: str = "is_active"
    IMEI_DATE_SCAN_FIELD: str = "date_scan"
    IMEI_BONUS_STATUS_FIELD: str = "status"
    PRODUCT_BONUS_FIELD: str = "x_bonus_amount"

    model_config = {
        "env_file": ".env",
        "populate_by_name": True,
    }
    ENV: str = "development"

settings = Settings()


