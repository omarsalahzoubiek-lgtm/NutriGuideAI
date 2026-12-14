# Local Groq trial

Use the backend from this same branch. Copy your existing private root .env only if
the updated checkout has none; retain the existing database credentials and JWT secret.
Never commit the key. Set:

    AI_ENABLED=true
    AI_PROVIDER=groq
    GROQ_API_KEY=<your private key>
    GROQ_CHAT_MODEL=qwen/qwen3.8-27b
    GROQ_VISION_MODEL=qwen/qwen3.8-27b
    GROQ_TRANSCRIBE_MODEL=whisper-large-v3-turbo
    AI_GLOBAL_CHAT_DAILY_LIMIT=20
    AI_GLOBAL_VISION_DAILY_LIMIT=10

Run from backend: uv sync --locked; uv run alembic upgrade head;
uv run pytest tests/ai/test_groq_gateway.py -q;
uv run uvicorn app.api.main:app --host 127.0.0.1 --port 8000

Migration 0011 scopes existing AI consent to its provider. Rebuild the mobile app
and accept the updated notice. Old clients cannot grant Groq consent. There is
no automatic cross-provider fallback. The original Gemini option remains available.

Use synthetic profile data for development; check Groq Data Controls and model
availability for your account. The app's quotas are not a guarantee of staying
inside upstream limits (one conversation can use multiple model requests).
This adapter does not change nutrition, planning, or safety calculations.
Run actual chat, tool, audio and photo tests before production use.
