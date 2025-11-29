from typing import List
from pydantic_settings import BaseSettings
from pydantic import AnyHttpUrl, field_validator


class Settings(BaseSettings):
    app_name: str = "FastAPI Starter"
    debug: bool = True
    version: str = "0.1.0"
    
    # Database
    database_url: str
    
    # Redis
    redis_url: str = "redis://localhost:6379/0"
    
    # JWT
    secret_key: str
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    
    # CORS
    allowed_origins: List[AnyHttpUrl] = []
    
    @field_validator('secret_key')
    @classmethod
    def validate_secret_key(cls, v: str) -> str:
        if len(v) < 32:
            raise ValueError('SECRET_KEY must be at least 32 characters long for security')
        return v

    @field_validator('access_token_expire_minutes')
    @classmethod
    def validate_token_expiry(cls, v: int) -> int:
        if v < 1 or v > 1440:  # Max 24 hours
            raise ValueError('ACCESS_TOKEN_EXPIRE_MINUTES must be between 1 and 1440')
        return v

    class Config:
        env_file = ".env"
        case_sensitive = False


settings = Settings()
