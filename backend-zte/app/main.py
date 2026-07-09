from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.modules.core_auth.auth_api import router as auth_router
from app.modules.zte_service.zte_api import router as zte_router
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

# NOTE: /api prefix restored here — the Flutter app's AuthService._baseUrl
# is 'http://.../api', so every route needs to live under /api to match.
app.include_router(auth_router, prefix="/api/auth", tags=["Authentification Globale"])
app.include_router(zte_router, prefix="/api/services/zte", tags=["Service ZTE - Points de Vente"])