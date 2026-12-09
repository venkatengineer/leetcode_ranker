from functools import lru_cache
from typing import List
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "CODE CLASH API"
    environment: str = "production"
    debug: bool = False

    # Database (PostgreSQL in production; SQLite supported for local tests)
    database_url: str = "postgresql+psycopg://codeclash:codeclash@postgres:5432/codeclash"

    # Security & Admin Auth
    jwt_secret_key: str = "CHANGE_ME_TO_A_64_CHAR_RANDOM_SECRET"
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 720
    admin_bootstrap_username: str = "admin"
    admin_bootstrap_password: str = "CHANGE_ME_STRONG_ADMIN_PASSWORD"

    # CORS
    cors_origins: str = "http://localhost:3000,https://admin.codeclash.app"

    # Rate Limiting
    rate_limit_requests: int = 120
    rate_limit_window_seconds: int = 60

    # External Integrations (Server-Side Secrets Only)
    github_token: str = ""
    firebase_credentials_path: str = ""
    trusted_external_domains: str = "github.com,www.github.com,leetcode.com,www.leetcode.com"

    @property
    def cors_origin_list(self) -> List[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def trusted_domain_list(self) -> List[str]:
        return [d.strip().lower() for d in self.trusted_external_domains.split(",") if d.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
