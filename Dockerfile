# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS web
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl ca-certificates unzip xz-utils zip libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*
ENV CI=true FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true PATH="/opt/flutter/bin:${PATH}"
# Flutter extracts a Gradle archive whose owner is outside Render's build UID range.
ENV TAR_OPTIONS=--no-same-owner
RUN git clone --depth 1 --branch 3.47.7 https://github.com/flutter/flutter.git /opt/flutter \
    && flutter precache --web
WORKDIR /src/mobile
COPY mobile/ ./
RUN flutter pub get --enforce-lockfile && flutter gen-l10n && bash tool/build_web.sh

FROM python:3.12-slim-bookworm AS runtime
COPY --from=ghcr.io/astral-sh/uv:0.13.15 /uv /usr/local/bin/uv
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 UV_PYTHON_DOWNLOADS=never \
    APP_ENV=production AI_ENABLED=false PORT=8000 NUTRIGUIDE_WEB_DIR=/srv/web \
    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 ca-certificates \
    && rm -rf /var/lib/apt/lists/* && useradd --create-home --uid 10001 app
WORKDIR /srv/backend
COPY backend/pyproject.toml backend/uv.lock ./
RUN uv sync --frozen --no-dev --no-cache
COPY backend/ ./
# The catalog pipeline writes its validation reports on first initialization.
RUN chown -R app:app /srv/backend/data/catalog
COPY --from=web /src/mobile/build/web/ /srv/web/
USER app
EXPOSE 8000
CMD ["/srv/backend/.venv/bin/python", "-m", "scripts.start_hosted"]
