from datetime import datetime, timedelta, timezone
import uuid
import pyotp
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import (
    AdminUser,
    AnalyticsEvent,
    Announcement,
    AnnouncementRead,
    AppUpdateConfig,
    AuditLog,
    Installation,
    NotificationLog,
)
from app.schemas.schemas import (
    AdminLoginIn,
    AdminTokenOut,
    AnnouncementIn,
    AnnouncementOut,
    InstallationOut,
    NotificationSendIn,
    NotificationSendOut,
    UpdateConfigIn,
)
from app.services.auth_service import (
    create_access_token,
    get_current_admin,
    verify_password,
    verify_totp,
)
from app.services.fcm_service import dispatch_fcm_notification, validate_trusted_url
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Admin"],
    dependencies=[Depends(enforce_rate_limit)],
)


def _record_audit(db: Session, actor: str, action: str, target: str = "", details: dict | None = None):
    db.add(
        AuditLog(
            actor=actor,
            action=action,
            target=target,
            details=details or {},
        )
    )
    db.commit()


@router.post("/login", response_model=AdminTokenOut)
def admin_login(payload: AdminLoginIn, db: Session = Depends(get_db)):
    admin = db.query(AdminUser).filter(AdminUser.username == payload.username).first()
    if admin is None or not admin.is_active or not verify_password(payload.password, admin.password_hash):
        _record_audit(db, payload.username, "admin_login_failed")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid administrator username or password.",
        )

    if admin.totp_enabled and admin.totp_secret:
        if not payload.totp_code or not verify_totp(admin.totp_secret, payload.totp_code):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Valid 2FA verification code required.",
            )

    token = create_access_token(admin.username)
    _record_audit(db, admin.username, "admin_login_success")
    return AdminTokenOut(
        access_token=token,
        username=admin.username,
        totp_enabled=admin.totp_enabled,
    )


@router.get("/me")
def admin_me(admin: AdminUser = Depends(get_current_admin)):
    return {
        "username": admin.username,
        "totp_enabled": admin.totp_enabled,
    }


@router.post("/2fa/setup")
def setup_2fa(
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    secret = pyotp.random_base32()
    admin.totp_secret = secret
    admin.totp_enabled = False
    db.commit()
    uri = pyotp.TOTP(secret).provisioning_uri(
        name=admin.username, issuer_name="CODE CLASH Admin"
    )
    return {"secret": secret, "otpauth_uri": uri}


@router.post("/2fa/enable")
def enable_2fa(
    code: str,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    if not admin.totp_secret or not verify_totp(admin.totp_secret, code):
        raise HTTPException(status_code=400, detail="Invalid 2FA verification code.")
    admin.totp_enabled = True
    db.commit()
    _record_audit(db, admin.username, "enable_2fa")
    return {"totp_enabled": True}


@router.get("/analytics")
def get_admin_analytics(
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    now = datetime.now(timezone.utc)
    day_ago = now - timedelta(days=1)
    month_ago = now - timedelta(days=30)

    total_registered = db.query(func.count(Installation.installation_id)).scalar() or 0
    active_installations = (
        db.query(func.count(Installation.installation_id))
        .filter(Installation.is_active.is_(True))
        .scalar()
        or 0
    )
    daily_active = (
        db.query(func.count(Installation.installation_id))
        .filter(
            Installation.is_active.is_(True),
            Installation.last_active_at >= day_ago,
        )
        .scalar()
        or 0
    )
    monthly_active = (
        db.query(func.count(Installation.installation_id))
        .filter(
            Installation.is_active.is_(True),
            Installation.last_active_at >= month_ago,
        )
        .scalar()
        or 0
    )
    new_today = (
        db.query(func.count(Installation.installation_id))
        .filter(Installation.first_registered_at >= day_ago)
        .scalar()
        or 0
    )

    version_rows = (
        db.query(Installation.app_version, func.count(Installation.installation_id))
        .group_by(Installation.app_version)
        .all()
    )
    platform_rows = (
        db.query(Installation.platform, func.count(Installation.installation_id))
        .group_by(Installation.platform)
        .all()
    )

    # New installations per day over last 14 days
    recent_installs = (
        db.query(Installation.first_registered_at)
        .filter(Installation.first_registered_at >= (now - timedelta(days=14)))
        .all()
    )
    growth_map: dict[str, int] = {}
    for (dt,) in recent_installs:
        day_str = dt.date().isoformat()
        growth_map[day_str] = growth_map.get(day_str, 0) + 1

    crash_count = (
        db.query(func.count(AnalyticsEvent.id))
        .filter(AnalyticsEvent.event_name.in_(["app_error", "crash"]))
        .scalar()
        or 0
    )

    return {
        "total_registered_installations": total_registered,
        "active_installations": active_installations,
        "daily_active_installations": daily_active,
        "monthly_active_installations": monthly_active,
        "new_installations_24h": new_today,
        "version_distribution": {v: c for v, c in version_rows},
        "platform_distribution": {p: c for p, c in platform_rows},
        "installation_growth": [
            {"date": k, "count": growth_map[k]} for k in sorted(growth_map.keys())
        ],
        "error_events_total": crash_count,
        "server_time": now.isoformat(),
    }


@router.get("/installations", response_model=list[InstallationOut])
def list_installations(
    search: str = Query(default=""),
    platform: str = Query(default=""),
    active_only: bool = Query(default=False),
    limit: int = Query(default=100, le=500),
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    q = db.query(Installation)
    if search.strip():
        like = f"%{search.strip()}%"
        q = q.filter(
            (Installation.installation_id.ilike(like))
            | (Installation.app_version.ilike(like))
        )
    if platform.strip():
        q = q.filter(Installation.platform == platform.strip().lower())
    if active_only:
        q = q.filter(Installation.is_active.is_(True))

    rows = q.order_by(Installation.last_active_at.desc()).limit(limit).all()
    return [
        InstallationOut(
            installation_id=r.installation_id,
            app_version=r.app_version,
            platform=r.platform,
            os_version=r.os_version,
            has_fcm_token=bool(r.fcm_token),
            analytics_opt_out=r.analytics_opt_out,
            is_active=r.is_active,
            first_registered_at=r.first_registered_at,
            last_active_at=r.last_active_at,
            last_heartbeat_at=r.last_heartbeat_at,
        )
        for r in rows
    ]


@router.patch("/installations/{installation_id}/deactivate")
def toggle_installation_active(
    installation_id: str,
    active: bool = Query(default=False),
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    row = (
        db.query(Installation)
        .filter(Installation.installation_id == installation_id)
        .first()
    )
    if row is None:
        raise HTTPException(status_code=404, detail="Installation not found.")
    row.is_active = active
    db.commit()
    _record_audit(
        db,
        admin.username,
        "installation_status_changed",
        installation_id,
        {"is_active": active},
    )
    return {"installation_id": installation_id, "is_active": active}


@router.get("/announcements", response_model=list[AnnouncementOut])
def admin_list_announcements(
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    rows = db.query(Announcement).order_by(Announcement.published_at.desc()).all()
    counts = dict(
        db.query(AnnouncementRead.announcement_id, func.count(AnnouncementRead.id))
        .group_by(AnnouncementRead.announcement_id)
        .all()
    )
    return [
        AnnouncementOut(
            id=r.id,
            title=r.title,
            summary=r.summary,
            body=r.body,
            category=r.category,
            priority=r.priority,
            image_url=r.image_url,
            external_url=r.external_url,
            internal_route=r.internal_route,
            version_tag=r.version_tag,
            is_published=r.is_published,
            is_archived=r.is_archived,
            scheduled_at=r.scheduled_at,
            published_at=r.published_at,
            read_count=counts.get(r.id, 0),
        )
        for r in rows
    ]


@router.post("/announcements", response_model=AnnouncementOut)
def create_announcement(
    payload: AnnouncementIn,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    try:
        ext_url = validate_trusted_url(payload.external_url)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    ann_id = str(uuid.uuid4())
    row = Announcement(
        id=ann_id,
        title=payload.title,
        summary=payload.summary,
        body=payload.body,
        category=payload.category,
        priority=payload.priority,
        image_url=payload.image_url,
        external_url=ext_url,
        internal_route=payload.internal_route,
        version_tag=payload.version_tag,
        is_published=payload.is_published,
        scheduled_at=payload.scheduled_at,
        published_at=payload.scheduled_at or datetime.now(timezone.utc),
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    _record_audit(db, admin.username, "create_announcement", ann_id, {"title": row.title})
    return AnnouncementOut(
        id=row.id,
        title=row.title,
        summary=row.summary,
        body=row.body,
        category=row.category,
        priority=row.priority,
        image_url=row.image_url,
        external_url=row.external_url,
        internal_route=row.internal_route,
        version_tag=row.version_tag,
        is_published=row.is_published,
        is_archived=row.is_archived,
        scheduled_at=row.scheduled_at,
        published_at=row.published_at,
        read_count=0,
    )


@router.put("/announcements/{announcement_id}", response_model=AnnouncementOut)
def update_announcement(
    announcement_id: str,
    payload: AnnouncementIn,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    row = db.query(Announcement).filter(Announcement.id == announcement_id).first()
    if row is None:
        raise HTTPException(status_code=404, detail="Announcement not found.")
    try:
        ext_url = validate_trusted_url(payload.external_url)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    row.title = payload.title
    row.summary = payload.summary
    row.body = payload.body
    row.category = payload.category
    row.priority = payload.priority
    row.image_url = payload.image_url
    row.external_url = ext_url
    row.internal_route = payload.internal_route
    row.version_tag = payload.version_tag
    row.is_published = payload.is_published
    row.scheduled_at = payload.scheduled_at
    db.commit()
    db.refresh(row)
    _record_audit(db, admin.username, "update_announcement", announcement_id)
    return AnnouncementOut(
        id=row.id,
        title=row.title,
        summary=row.summary,
        body=row.body,
        category=row.category,
        priority=row.priority,
        image_url=row.image_url,
        external_url=row.external_url,
        internal_route=row.internal_route,
        version_tag=row.version_tag,
        is_published=row.is_published,
        is_archived=row.is_archived,
        scheduled_at=row.scheduled_at,
        published_at=row.published_at,
        read_count=0,
    )


@router.post("/announcements/{announcement_id}/archive")
def archive_announcement(
    announcement_id: str,
    archived: bool = Query(default=True),
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    row = db.query(Announcement).filter(Announcement.id == announcement_id).first()
    if row is None:
        raise HTTPException(status_code=404, detail="Announcement not found.")
    row.is_archived = archived
    db.commit()
    _record_audit(db, admin.username, "archive_announcement", announcement_id, {"archived": archived})
    return {"id": announcement_id, "is_archived": archived}


@router.delete("/announcements/{announcement_id}")
def delete_announcement(
    announcement_id: str,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    row = db.query(Announcement).filter(Announcement.id == announcement_id).first()
    if row is None:
        raise HTTPException(status_code=404, detail="Announcement not found.")
    db.delete(row)
    db.commit()
    _record_audit(db, admin.username, "delete_announcement", announcement_id)
    return {"deleted": True}


@router.post("/notifications/send", response_model=NotificationSendOut)
def send_notification(
    payload: NotificationSendIn,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    if not payload.confirmed:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Explicit administrator confirmation (confirmed=true) is required before broadcasting notifications.",
        )

    try:
        log = dispatch_fcm_notification(
            db,
            title=payload.title,
            body=payload.body,
            category=payload.category,
            audience=payload.audience,
            audience_filter=payload.audience_filter,
            internal_route=payload.internal_route,
            external_url=payload.external_url,
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    _record_audit(
        db,
        admin.username,
        "send_notification",
        str(log.id),
        {"title": payload.title, "audience": payload.audience, "sent": log.sent_count},
    )
    return NotificationSendOut(
        id=log.id,
        targeted_count=log.targeted_count,
        sent_count=log.sent_count,
        failed_count=log.failed_count,
        status_note=log.status_note,
        created_at=log.created_at,
    )


@router.get("/notifications/history")
def notification_history(
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    rows = (
        db.query(NotificationLog)
        .order_by(NotificationLog.created_at.desc())
        .limit(50)
        .all()
    )
    return [
        {
            "id": r.id,
            "title": r.title,
            "body": r.body,
            "category": r.category,
            "audience": r.audience,
            "targeted_count": r.targeted_count,
            "sent_count": r.sent_count,
            "failed_count": r.failed_count,
            "status_note": r.status_note,
            "created_at": r.created_at.isoformat(),
        }
        for r in rows
    ]


@router.get("/updates")
def get_update_config(
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    cfg = db.query(AppUpdateConfig).filter(AppUpdateConfig.id == 1).first()
    if cfg is None:
        cfg = AppUpdateConfig(id=1)
        db.add(cfg)
        db.commit()
        db.refresh(cfg)
    return {
        "latest_version": cfg.latest_version,
        "minimum_supported_version": cfg.minimum_supported_version,
        "release_title": cfg.release_title,
        "release_notes": cfg.release_notes,
        "github_release_url": cfg.github_release_url,
        "apk_download_url": cfg.apk_download_url,
        "is_mandatory": cfg.is_mandatory,
        "published_at": cfg.published_at.isoformat(),
    }


@router.put("/updates")
def update_release_config(
    payload: UpdateConfigIn,
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    try:
        gh_url = validate_trusted_url(payload.github_release_url)
        apk_url = validate_trusted_url(payload.apk_download_url) if payload.apk_download_url else ""
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    cfg = db.query(AppUpdateConfig).filter(AppUpdateConfig.id == 1).first()
    if cfg is None:
        cfg = AppUpdateConfig(id=1)
        db.add(cfg)

    cfg.latest_version = payload.latest_version
    cfg.minimum_supported_version = payload.minimum_supported_version
    cfg.release_title = payload.release_title
    cfg.release_notes = payload.release_notes
    cfg.github_release_url = gh_url or ""
    cfg.apk_download_url = apk_url or ""
    cfg.is_mandatory = payload.is_mandatory
    cfg.published_at = datetime.now(timezone.utc)
    db.commit()
    _record_audit(
        db,
        admin.username,
        "update_release_config",
        payload.latest_version,
        {"mandatory": payload.is_mandatory},
    )
    return {"ok": True, "latest_version": cfg.latest_version}


@router.get("/audit-logs")
def get_audit_logs(
    limit: int = Query(default=100, le=300),
    admin: AdminUser = Depends(get_current_admin),
    db: Session = Depends(get_db),
):
    rows = (
        db.query(AuditLog)
        .order_by(AuditLog.created_at.desc())
        .limit(limit)
        .all()
    )
    return [
        {
            "id": r.id,
            "actor": r.actor,
            "action": r.action,
            "target": r.target,
            "details": r.details,
            "created_at": r.created_at.isoformat(),
        }
        for r in rows
    ]
