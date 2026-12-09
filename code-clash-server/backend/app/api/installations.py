from datetime import datetime, timezone
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import Installation
from app.schemas.schemas import InstallationHeartbeatIn, InstallationRegisterIn
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/installations",
    tags=["Installations"],
    dependencies=[Depends(enforce_rate_limit)],
)


@router.post("/register")
def register_installation(
    payload: InstallationRegisterIn,
    db: Session = Depends(get_db),
):
    now = datetime.now(timezone.utc)
    existing = (
        db.query(Installation)
        .filter(Installation.installation_id == payload.installation_id)
        .first()
    )
    if existing:
        existing.app_version = payload.app_version
        existing.platform = payload.platform.lower()
        existing.os_version = payload.os_version
        existing.analytics_opt_out = payload.analytics_opt_out
        if payload.fcm_token and not payload.analytics_opt_out:
            existing.fcm_token = payload.fcm_token
        elif payload.analytics_opt_out:
            existing.fcm_token = None
        existing.last_active_at = now
        existing.last_heartbeat_at = now
    else:
        db.add(
            Installation(
                installation_id=payload.installation_id,
                app_version=payload.app_version,
                platform=payload.platform.lower(),
                os_version=payload.os_version,
                fcm_token=None if payload.analytics_opt_out else payload.fcm_token,
                analytics_opt_out=payload.analytics_opt_out,
                is_active=True,
                first_registered_at=now,
                last_active_at=now,
                last_heartbeat_at=now,
            )
        )
    db.commit()
    return {"registered": True, "installation_id": payload.installation_id}


@router.post("/heartbeat")
def heartbeat_installation(
    payload: InstallationHeartbeatIn,
    db: Session = Depends(get_db),
):
    now = datetime.now(timezone.utc)
    existing = (
        db.query(Installation)
        .filter(Installation.installation_id == payload.installation_id)
        .first()
    )
    if existing is None:
        db.add(
            Installation(
                installation_id=payload.installation_id,
                app_version=payload.app_version,
                platform=payload.platform.lower(),
                fcm_token=None if payload.analytics_opt_out else payload.fcm_token,
                analytics_opt_out=payload.analytics_opt_out,
                is_active=True,
                first_registered_at=now,
                last_active_at=now,
                last_heartbeat_at=now,
            )
        )
    else:
        existing.app_version = payload.app_version
        existing.platform = payload.platform.lower()
        existing.analytics_opt_out = payload.analytics_opt_out
        if payload.fcm_token and not payload.analytics_opt_out:
            existing.fcm_token = payload.fcm_token
        elif payload.analytics_opt_out:
            existing.fcm_token = None
        existing.last_active_at = now
        existing.last_heartbeat_at = now
    db.commit()
    return {"ok": True, "last_heartbeat_at": now.isoformat()}
