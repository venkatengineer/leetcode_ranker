from datetime import datetime, timezone
from urllib.parse import urlparse
from app.config import get_settings
from app.models.entities import Installation, NotificationLog
from sqlalchemy.orm import Session

try:
    import firebase_admin
    from firebase_admin import credentials, messaging
except ImportError:  # pragma: no cover
    firebase_admin = None
    credentials = None
    messaging = None


def validate_trusted_url(url: str | None) -> str | None:
    if url is None or not url.strip():
        return None
    parsed = urlparse(url.strip())
    if parsed.scheme != "https":
        raise ValueError("External URLs must use HTTPS.")
    host = (parsed.hostname or "").lower()
    allowed = get_settings().trusted_domain_list
    if host not in allowed:
        raise ValueError(
            f"Untrusted external domain '{host}'. Allowed: {', '.join(allowed)}"
        )
    return url.strip()


def _init_firebase_if_needed() -> bool:
    settings = get_settings()
    if firebase_admin is None or not settings.firebase_credentials_path:
        return False
    if not firebase_admin._apps:
        cred = credentials.Certificate(settings.firebase_credentials_path)
        firebase_admin.initialize_app(cred)
    return True


def dispatch_fcm_notification(
    db: Session,
    *,
    title: str,
    body: str,
    category: str,
    audience: str,
    audience_filter: str | None,
    internal_route: str | None,
    external_url: str | None,
) -> NotificationLog:
    validated_url = validate_trusted_url(external_url)

    query = db.query(Installation).filter(
        Installation.fcm_token.isnot(None),
        Installation.fcm_token != "",
    )
    if audience == "all_active":
        query = query.filter(Installation.is_active.is_(True))
    elif audience == "app_version" and audience_filter:
        query = query.filter(
            Installation.is_active.is_(True),
            Installation.app_version == audience_filter,
        )
    elif audience == "platform" and audience_filter:
        query = query.filter(
            Installation.is_active.is_(True),
            Installation.platform == audience_filter,
        )

    targets = query.all()
    tokens = [t.fcm_token for t in targets if t.fcm_token]

    sent = 0
    failed = 0
    status_note = ""

    if not tokens:
        status_note = "No registered FCM device tokens matched the selected audience."
    elif not _init_firebase_if_needed():
        failed = len(tokens)
        status_note = (
            "FCM credentials not configured on server (set FIREBASE_CREDENTIALS_PATH)."
        )
    else:
        data_payload = {
            "category": category,
            "internal_route": internal_route or "",
            "external_url": validated_url or "",
        }
        # Dispatch in batches of 500 per FCM multicast limit
        for i in range(0, len(tokens), 500):
            chunk = tokens[i : i + 500]
            msg = messaging.MulticastMessage(
                notification=messaging.Notification(title=title, body=body),
                data=data_payload,
                tokens=chunk,
            )
            batch_resp = messaging.send_each_for_multicast(msg)
            sent += batch_resp.success_count
            failed += batch_resp.failure_count

            # Expired / unregistered token cleanup
            for idx, resp in enumerate(batch_resp.responses):
                if not resp.success and resp.exception is not None:
                    code = getattr(resp.exception, "code", "")
                    if "registration-token-not-registered" in str(code).lower():
                        bad_token = chunk[idx]
                        for inst in targets:
                            if inst.fcm_token == bad_token:
                                inst.fcm_token = None
        db.commit()
        status_note = f"Dispatched via Firebase Admin SDK ({sent} delivered, {failed} failed)."

    log = NotificationLog(
        title=title,
        body=body,
        category=category,
        audience=audience,
        audience_filter=audience_filter,
        internal_route=internal_route,
        external_url=validated_url,
        targeted_count=len(tokens),
        sent_count=sent,
        failed_count=failed,
        status_note=status_note,
        created_at=datetime.now(timezone.utc),
    )
    db.add(log)
    db.commit()
    db.refresh(log)
    return log
