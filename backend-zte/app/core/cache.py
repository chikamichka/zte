import os
# pyrefly: ignore [missing-import]
import redis
# pyrefly: ignore [missing-import]
from redis.connection import ConnectionPool
from app.core.config import settings

ENV = os.getenv("ENV", "development")

if ENV == "production":
    # Vrai Redis — pour Ubuntu en prod
    _pool = ConnectionPool.from_url(
        settings.REDIS_URL,
        max_connections=20,
        decode_responses=True,
    )
    redis_client = redis.Redis(connection_pool=_pool)
else:
    # FakeRedis — pour Windows en dev (aucun serveur requis)
    import fakeredis
    redis_client = fakeredis.FakeRedis(decode_responses=True)