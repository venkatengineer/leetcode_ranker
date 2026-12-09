from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api import (
    admin,
    analytics,
    announcements,
    github,
    health,
    installations,
    notifications,
    updates,
)
from app.config import get_settings
from app.database.session import Base, SessionLocal, engine
from app.models.entities import AppUpdateConfig
from app.services.auth_service import ensure_bootstrap_admin


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        ensure_bootstrap_admin(db)
        if db.query(AppUpdateConfig).filter(AppUpdateConfig.id == 1).first() is None:
            db.add(AppUpdateConfig(id=1))
            db.commit()
    finally:
        db.close()
    yield


def create_app() -> FastAPI:
    settings = get_settings()
    app = FastAPI(
        title=settings.app_name,
        version="1.3.0",
        description="Self-hosted community backend, GitHub GraphQL proxy, installation analytics, announcements, FCM notifications, and APK release manager for CODE CLASH.",
        lifespan=lifespan,
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.middleware("http")
    async def no_cache_admin_and_api(request, call_next):
        response = await call_next(request)
        if request.url.path.startswith("/api/"):
            response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate"
        return response

    app.include_router(health.router)
    app.include_router(installations.router)
    app.include_router(analytics.router)
    app.include_router(announcements.router)
    app.include_router(notifications.router)
    app.include_router(updates.router)
    app.include_router(github.router)
    app.include_router(admin.router)
    return app


app = create_app()
