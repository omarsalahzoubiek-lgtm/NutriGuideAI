from functools import lru_cache
from pathlib import Path
from typing import Literal

from pydantic import SecretStr, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

REPO_ROOT = Path(__file__).resolve().parents[3]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=REPO_ROOT / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
        case_sensitive=True,
    )

    DATABASE_URL: str
    APP_ENV: Literal["development", "test", "production"] = "development"
    CORS_ORIGINS: list[str] = []
    JWT_SECRET: SecretStr
    ACCESS_TOKEN_MINUTES: int = 15
    REFRESH_TOKEN_DAYS: int = 30
    RATE_LIMIT_ENABLED: bool = True
    PLANNER_MAX_CONCURRENT: int = 2
    # #290: plans are cpsat_v2_learned when true, cpsat_v1 when false.
    ML_PLANNING_ENABLED: bool = True
    CATALOG_MANIFEST_PATH: Path = (
        REPO_ROOT / "backend" / "data" / "catalog" / "DATASET_MANIFEST.yaml"
    )
    # v2 smart assistant. The key lives only here (backend .env), never in the app or git.
    AI_ENABLED: bool = True
    AI_PROVIDER: Literal["gemini", "groq"] = "gemini"
    GROQ_API_KEY: SecretStr | None = None
    GROQ_CHAT_MODEL: str = "qwen/qwen3.8-27b"
    GROQ_VISION_MODEL: str = "qwen/qwen3.8-27b"
    GROQ_TRANSCRIBE_MODEL: str = "whisper-large-v3-turbo"
    GEMINI_API_KEY: SecretStr | None = None
    GEMINI_CHAT_MODEL: str = "gemini-3.1-flash-lite"
    GEMINI_VISION_MODEL: str = "gemini-3.1-flash-lite"
    # Used after the primary model answers 404, 503 or 504. Empty means no fallback.
    GEMINI_FALLBACK_MODEL: str = "gemini-3.5-flash"
    GEMINI_TIMEOUT_SECONDS: float = 30.0
    GEMINI_MAX_RETRIES: int = 2
    # One user request, including retries and the fallback model.
    # For chat this is the wait until the first token or tool call.
    GEMINI_REQUEST_BUDGET_SECONDS: float = 25.0
    GEMINI_STREAM_MAX_SECONDS: float = 60.0
    AI_CHAT_DAILY_LIMIT: int = 30
    AI_VISION_DAILY_LIMIT: int = 10
    # Project-wide caps per Pacific day; set to about 80% of the Gemini project's daily limit.
    AI_GLOBAL_CHAT_DAILY_LIMIT: int = 200
    AI_GLOBAL_VISION_DAILY_LIMIT: int = 100
    # Open Food Facts product reads (v3.6 API, 15 reads/min/IP).
    OFF_BASE_URL: str = "https://world.openfoodfacts.org"
    OFF_API_VERSION: str = "v3.6"
    OFF_CONTACT: str = ""
    OFF_TIMEOUT_SECONDS: float = 8.0
    OFF_READS_PER_MINUTE: int = 15
    PRODUCT_CACHE_DAYS: int = 30

    @property
    def ai_chat_model(self) -> str:
        return self.GROQ_CHAT_MODEL if self.AI_PROVIDER == "groq" else self.GEMINI_CHAT_MODEL

    @property
    def ai_vision_model(self) -> str:
        return self.GROQ_VISION_MODEL if self.AI_PROVIDER == "groq" else self.GEMINI_VISION_MODEL

    @property
    def ai_transcribe_model(self) -> str:
        return self.GROQ_TRANSCRIBE_MODEL if self.AI_PROVIDER == "groq" else self.GEMINI_CHAT_MODEL

    @property
    def ai_fallback_model(self) -> str:
        # No automatic cross-provider fallback.
        return "" if self.AI_PROVIDER == "groq" else self.GEMINI_FALLBACK_MODEL

    @field_validator("DATABASE_URL")
    @classmethod
    def require_psycopg_driver(cls, value: str) -> str:
        if not value.startswith("postgresql+psycopg://"):
            raise ValueError("DATABASE_URL must use the psycopg 3 driver: postgresql+psycopg://...")
        return value

    @field_validator("JWT_SECRET")
    @classmethod
    def jwt_secret_is_long_enough(cls, value: SecretStr) -> SecretStr:
        if len(value.get_secret_value()) < 32:
            raise ValueError("JWT_SECRET must be at least 32 characters")
        return value


@lru_cache
def get_settings() -> Settings:
    return Settings()
