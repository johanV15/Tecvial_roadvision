from pydantic_settings import BaseSettings, SettingsConfigDict
from typing import List

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", case_sensitive=False)

    # App
    app_name: str = "Tecvial Roadvision"
    app_env: str = "development"
    app_debug: bool = True
    app_secret_key: str = "dev-secret-key"
    app_port: int = 8000

    # Database
    database_url: str = "postgresql+asyncpg://tecvial_user:password@localhost:5432/tecvial_db"

    # Redis
    redis_url: str = "redis://localhost:6379/0"

    # JWT
    jwt_secret_key: str = "dev-jwt-secret"
    jwt_algorithm: str = "HS256"
    jwt_access_token_expire_minutes: int = 60

    # Celery
    celery_broker_url: str = "redis://localhost:6379/1"
    celery_result_backend: str = "redis://localhost:6379/2"

    # Storage
    minio_endpoint: str = "localhost:9000"
    minio_access_key: str = "minio_access"
    minio_secret_key: str = "minio_secret"
    minio_bucket_videos: str = "tecvial-videos"
    minio_bucket_reports: str = "tecvial-reports"
    minio_secure: bool = False

    # Camera defaults
    default_camera_height_m: float = 1.6
    default_fov_horizontal_deg: float = 120.0
    default_fov_vertical_deg: float = 90.0
    default_image_width_px: int = 1920
    default_image_height_px: int = 1080

    # AI Model
    depth_model_name: str = "LiheYoung/depth-anything-large-hf"
    depth_model_device: str = "cpu"

    # CORS
    cors_origins: List[str] = ["http://localhost:5173", "http://localhost:3000"]

settings = Settings()
