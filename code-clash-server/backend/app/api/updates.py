from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import AppUpdateConfig
from app.schemas.schemas import UpdateCheckOut
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/updates",
    tags=["Updates"],
    dependencies=[Depends(enforce_rate_limit)],
)


def compare_semver(a: str, b: str) -> int:
    def parse(v: str) -> tuple[int, int, int]:
        clean = v.split("+")[0].strip().lstrip("v")
        parts = clean.split(".")
        nums = [int(parts[i]) if i < len(parts) and parts[i].isdigit() else 0 for i in range(3)]
        return (nums[0], nums[1], nums[2])

    pa, pb = parse(a), parse(b)
    return (pa > pb) - (pa < pb)


@router.get("/check", response_model=UpdateCheckOut)
def check_for_updates(
    version: str = Query(default="1.0.0"),
    db: Session = Depends(get_db),
):
    cfg = db.query(AppUpdateConfig).filter(AppUpdateConfig.id == 1).first()
    if cfg is None:
        cfg = AppUpdateConfig(id=1)
        db.add(cfg)
        db.commit()
        db.refresh(cfg)

    update_available = compare_semver(version, cfg.latest_version) < 0
    below_min = compare_semver(version, cfg.minimum_supported_version) < 0
    return UpdateCheckOut(
        current_version=version,
        latest_version=cfg.latest_version,
        minimum_supported_version=cfg.minimum_supported_version,
        release_title=cfg.release_title,
        release_notes=cfg.release_notes,
        github_release_url=cfg.github_release_url,
        apk_download_url=cfg.apk_download_url,
        is_mandatory=cfg.is_mandatory or below_min,
        update_available=update_available,
        published_at=cfg.published_at,
    )
