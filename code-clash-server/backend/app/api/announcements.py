from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func, or_
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import Announcement, AnnouncementRead
from app.schemas.schemas import AnnouncementOut, AnnouncementReadIn
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/announcements",
    tags=["Announcements"],
    dependencies=[Depends(enforce_rate_limit)],
)


def _to_out(a: Announcement, read_count: int = 0) -> AnnouncementOut:
    return AnnouncementOut(
        id=a.id,
        title=a.title,
        summary=a.summary,
        body=a.body,
        category=a.category,
        priority=a.priority,
        image_url=a.image_url,
        external_url=a.external_url,
        internal_route=a.internal_route,
        version_tag=a.version_tag,
        is_published=a.is_published,
        is_archived=a.is_archived,
        scheduled_at=a.scheduled_at,
        published_at=a.published_at,
        read_count=read_count,
    )


@router.get("", response_model=list[AnnouncementOut])
def list_public_announcements(db: Session = Depends(get_db)):
    now = datetime.now(timezone.utc)
    rows = (
        db.query(Announcement)
        .filter(
            Announcement.is_published.is_(True),
            Announcement.is_archived.is_(False),
            or_(
                Announcement.scheduled_at.is_(None),
                Announcement.scheduled_at <= now,
            ),
        )
        .order_by(Announcement.published_at.desc())
        .all()
    )
    return [_to_out(r) for r in rows]


@router.get("/{announcement_id}", response_model=AnnouncementOut)
def get_announcement(announcement_id: str, db: Session = Depends(get_db)):
    row = db.query(Announcement).filter(Announcement.id == announcement_id).first()
    if row is None or not row.is_published or row.is_archived:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Announcement not found.",
        )
    count = (
        db.query(func.count(AnnouncementRead.id))
        .filter(AnnouncementRead.announcement_id == announcement_id)
        .scalar()
        or 0
    )
    return _to_out(row, read_count=count)


@router.post("/{announcement_id}/read")
def mark_announcement_read(
    announcement_id: str,
    payload: AnnouncementReadIn,
    db: Session = Depends(get_db),
):
    exists = (
        db.query(AnnouncementRead)
        .filter(
            AnnouncementRead.announcement_id == announcement_id,
            AnnouncementRead.installation_id == payload.installation_id,
        )
        .first()
    )
    if exists is None:
        db.add(
            AnnouncementRead(
                announcement_id=announcement_id,
                installation_id=payload.installation_id,
            )
        )
        db.commit()
    return {"ok": True}
