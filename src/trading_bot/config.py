from typing import Literal

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    trading_mode: Literal["paper", "live"] = "paper"
    app_env: Literal["dev", "prod"] = "dev"

    alpaca_paper_api_key: SecretStr | None = None
    alpaca_paper_secret_key: SecretStr | None = None
    alpaca_paper_base_url: str = "https://paper-api.alpaca.markets"

    alpaca_live_api_key: SecretStr | None = None
    alpaca_live_secret_key: SecretStr | None = None
    alpaca_live_base_url: str = "https://api.alpaca.markets"

    alpaca_data_base_url: str = "https://data.alpaca.markets"

    anthropic_api_key: SecretStr | None = None
    openai_api_key: SecretStr | None = None
    google_api_key: SecretStr | None = None
    deepseek_api_key: SecretStr | None = None
    kimi_api_key: SecretStr | None = None
    xai_api_key: SecretStr | None = None

    llm_market_researcher: str = "anthropic/claude-opus-4-7"
    llm_technical_analyst: str = "openai/gpt-5"
    llm_macro_strategist: str = "gemini/gemini-2.5-pro"
    llm_sentiment_specialist: str = "deepseek/deepseek-chat"
    llm_debate_coordinator: str = "anthropic/claude-opus-4-7"
    llm_risk_reviewer: str = "anthropic/claude-sonnet-4-6"
    llm_strategy_improver: str = "anthropic/claude-opus-4-7"

    postgres_host: str = "postgres"
    postgres_port: int = 5432
    postgres_db: str = "trading_bot"
    postgres_user: str = "trading_bot"
    postgres_password: SecretStr = Field(default=SecretStr(""))

    redis_host: str = "redis"
    redis_port: int = 6379
    redis_password: SecretStr | None = None

    telegram_bot_token: SecretStr | None = None
    telegram_chat_id: str | None = None

    email_smtp_host: str = "smtp.gmail.com"
    email_smtp_port: int = 587
    email_smtp_username: str | None = None
    email_smtp_password: SecretStr | None = None
    email_from: str | None = None
    email_to: str | None = None

    logfire_token: SecretStr | None = None
    logfire_project: str = "trading-claude-bot"

    polygon_api_key: SecretStr | None = None
    newsapi_key: SecretStr | None = None
    alphavantage_key: SecretStr | None = None

    @property
    def alpaca_base_url(self) -> str:
        return self.alpaca_live_base_url if self.trading_mode == "live" else self.alpaca_paper_base_url

    @property
    def alpaca_api_key(self) -> SecretStr | None:
        return self.alpaca_live_api_key if self.trading_mode == "live" else self.alpaca_paper_api_key

    @property
    def alpaca_secret_key(self) -> SecretStr | None:
        return self.alpaca_live_secret_key if self.trading_mode == "live" else self.alpaca_paper_secret_key

    @property
    def postgres_dsn(self) -> str:
        return (
            f"postgresql+psycopg://{self.postgres_user}:{self.postgres_password.get_secret_value()}"
            f"@{self.postgres_host}:{self.postgres_port}/{self.postgres_db}"
        )

    @property
    def redis_url(self) -> str:
        auth = f":{self.redis_password.get_secret_value()}@" if self.redis_password else ""
        return f"redis://{auth}{self.redis_host}:{self.redis_port}/0"


settings = Settings()
