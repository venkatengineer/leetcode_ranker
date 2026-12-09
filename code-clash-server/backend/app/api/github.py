from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from app.database.session import get_db
from app.models.entities import GitHubSnapshot
from app.services.github_service import fetch_github_profile_analytics
from app.services.rate_limit import enforce_rate_limit

router = APIRouter(
    prefix="/api/v1/github",
    tags=["GitHub"],
    dependencies=[Depends(enforce_rate_limit)],
)


@router.get("/profile/{username}")
async def get_github_profile(username: str, db: Session = Depends(get_db)):
    return await fetch_github_profile_analytics(username, db)


@router.get("/analytics/{username}")
async def get_github_analytics(username: str, db: Session = Depends(get_db)):
    profile = await fetch_github_profile_analytics(username, db)
    history = (
        db.query(GitHubSnapshot)
        .filter(GitHubSnapshot.username == profile["username"])
        .order_by(GitHubSnapshot.snapshot_date.asc())
        .all()
    )
    return {
        "profile": profile,
        "history": [
            {
                "date": h.snapshot_date,
                "total_contributions": h.total_contributions,
                "public_repos": h.public_repos,
                "total_stars": h.total_stars,
                "current_streak": h.current_streak,
                "pull_requests_merged": h.pull_requests_merged,
            }
            for h in history
        ],
    }


@router.get("/leaderboard")
async def get_github_leaderboard(
    usernames: str = Query(default=""),
    sort_by: str = Query(default="total_contributions"),
    db: Session = Depends(get_db),
):
    handles = [u.strip() for u in usernames.split(",") if u.strip()]
    items = []
    for handle in handles[:25]:
        try:
            items.append(await fetch_github_profile_analytics(handle, db))
        except Exception:
            continue

    items.sort(key=lambda x: (x.get(sort_by) or 0), reverse=True)
    for idx, item in enumerate(items, start=1):
        item["rank"] = idx
    return {"sort_by": sort_by, "items": items}
