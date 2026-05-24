from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.imei_api import router as imei_router
from app.api.pdv_api import router as pdv_router
from app.core.config import settings

app = FastAPI()
origins = [
    "http://localhost:3000",
    "http://localhost:3001",
    "http://127.0.0.1:3000",
    "http://127.0.0.1:3001",
    "http://172.20.0.1:3000",
    "http://172.20.0.1:3001",
]

if settings.CORS_ORIGINS:
    for origin in settings.CORS_ORIGINS.split(","):
        o_clean = origin.strip()
        if o_clean and o_clean not in origins:
            origins.append(o_clean)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(pdv_router, prefix="/api")
app.include_router(imei_router, prefix="/api")
