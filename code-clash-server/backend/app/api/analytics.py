from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import AnalyticsEvent, Installation
from app.schemas.schemas import AnalyticsEventIn
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/analytics",
    tags=["Analytics"],
    dependencies=[Depends(enforce_rate_limit)],
)


@router.post("/event")
def record_analytics_event(
    payload: AnalyticsEventIn,
    db: Session = Depends(get_db),
):
    inst = (
        db.query(Installation)
        .filter(Installation.installation_id == payload.installation_id)
        .first()
    )
    if inst is not None and inst.analytics_opt_out:
        return {"accepted": False, "reason": "opt_out"}

    db.add(
        AnalyticsEvent(
            installation_id=payload.installation_id,
            event_name=payload.event_name,
            properties=payload.properties,
        )
    )
    db.commit()
    return {"accepted": True}
