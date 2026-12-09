from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import Installation, NotificationLog
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/notifications",
    tags=["Notifications"],
    dependencies=[Depends(enforce_rate_limit)],
)


@router.get("/feed")
def get_notification_feed(
    installation_id: str = Query(default=""),
    limit: int = Query(default=20, le=50),
    db: Session = Depends(get_db),
):
    inst = None
    if installation_id.strip():
        inst = (
            db.query(Installation)
            .filter(Installation.installation_id == installation_id.strip())
            .first()
        )

    logs = (
        db.query(NotificationLog)
        .order_by(NotificationLog.created_at.desc())
        .limit(limit)
        .all()
    )

    items = []
    for log in logs:
        if log.audience == "platform" and inst and log.audience_filter:
            if inst.platform.lower() != log.audience_filter.lower():
                continue
        if log.audience == "app_version" and inst and log.audience_filter:
            if inst.app_version != log.audience_filter:
                continue
        if log.audience == "all_active" and inst and not inst.is_active:
            continue

        items.append(
            {
                "id": log.id,
                "title": log.title,
                "body": log.body,
                "category": log.category,
                "internal_route": log.internal_route,
                "external_url": log.external_url,
                "created_at": log.created_at.isoformat(),
            }
        )

    return items
