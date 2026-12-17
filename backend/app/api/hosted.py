"""Serve the compiled Flutter client on the same origin as the existing API."""

import os
from pathlib import Path

from starlette.datastructures import MutableHeaders
from starlette.staticfiles import StaticFiles
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from app.api.main import create_app


class HostedHeaders:
    def __init__(self, application: ASGIApp) -> None:
        self.application = application

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        async def headers(message: Message) -> None:
            if message["type"] == "http.response.start":
                values = MutableHeaders(scope=message)
                values["X-Content-Type-Options"] = "nosniff"
                values["Referrer-Policy"] = "no-referrer"
                values["X-Frame-Options"] = "DENY"
                if scope.get("scheme") == "https":
                    values["Strict-Transport-Security"] = "max-age=31536000"
                if scope["path"].startswith("/api/"):
                    values["Cache-Control"] = "no-store"
                else:
                    # Flutter emits stable names for its boot and application scripts.
                    values["Cache-Control"] = "no-cache"
            await send(message)

        await self.application(scope, receive, headers)


web = Path(os.environ["NUTRIGUIDE_WEB_DIR"]).resolve(strict=True)
for asset in (
    "index.html",
    "flutter_bootstrap.js",
    "main.dart.js",
    "sqlite3.wasm",
    "drift_worker.js",
):
    if not (web / asset).is_file():
        raise RuntimeError(f"Missing Flutter release asset {asset}")
api = create_app()
api.mount("/", StaticFiles(directory=web, html=True), name="web")
app = HostedHeaders(api)
