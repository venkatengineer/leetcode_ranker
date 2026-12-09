from datetime import datetime, timedelta, timezone
import time
import httpx
from fastapi import HTTPException, status
from sqlalchemy.orm import Session
from app.config import get_settings
from app.models.entities import GitHubSnapshot

_CACHE_TTL_SECONDS = 300
_MEMORY_CACHE: dict[str, tuple[float, dict]] = {}

_GRAPHQL_QUERY = """
query($login: String!, $from: DateTime!, $to: DateTime!) {
  user(login: $login) {
    login
    name
    avatarUrl
    bio
    followers { totalCount }
    following { totalCount }
    repositories(first: 100, ownerAffiliations: OWNER, orderBy: {field: STARGAZERS, direction: DESC}) {
      totalCount
      nodes {
        name
        description
        stargazerCount
        forkCount
        pushedAt
        primaryLanguage { name }
        issues(states: OPEN) { totalCount }
      }
    }
    contributionsCollection(from: $from, to: $to) {
      totalCommitContributions
      totalPullRequestContributions
      totalIssueContributions
      totalPullRequestReviewContributions
      contributionCalendar {
        totalContributions
        weeks {
          contributionDays {
            date
            contributionCount
          }
        }
      }
    }
    pullRequests(first: 1) { totalCount }
    mergedPrs: pullRequests(first: 1, states: MERGED) { totalCount }
    issues(first: 1) { totalCount }
    closedIssues: issues(first: 1, states: CLOSED) { totalCount }
  }
}
"""


def _compute_streaks(daily: dict[str, int]) -> tuple[int, int, str | None, float, int]:
    if not daily:
        return 0, 0, None, 0.0, 0
    sorted_days = sorted(daily.keys())
    longest = 0
    run = 0
    prev_dt = None
    active_days = 0
    total_sum = 0
    best_day = None
    best_count = 0

    for d_str in sorted_days:
        cnt = daily[d_str]
        dt = datetime.strptime(d_str, "%Y-%m-%d").date()
        if cnt > 0:
            active_days += 1
            total_sum += cnt
            if cnt > best_count:
                best_count = cnt
                best_day = d_str
            if prev_dt and (dt - prev_dt).days == 1:
                run += 1
            else:
                run = 1
            if run > longest:
                longest = run
            prev_dt = dt
        else:
            run = 0
            prev_dt = None

    today = datetime.now(timezone.utc).date()
    cursor = today if daily.get(today.isoformat(), 0) > 0 else (today - timedelta(days=1))
    current = 0
    while daily.get(cursor.isoformat(), 0) > 0:
        current += 1
        cursor = cursor - timedelta(days=1)

    avg = (total_sum / active_days) if active_days > 0 else 0.0
    return current, longest, best_day, round(avg, 2), active_days


async def fetch_github_profile_analytics(username: str, db: Session) -> dict:
    clean = username.strip()
    cache_key = clean.lower()
    cached = _MEMORY_CACHE.get(cache_key)
    if cached and (time.monotonic() - cached[0]) < _CACHE_TTL_SECONDS:
        return cached[1]

    settings = get_settings()
    if settings.github_token:
        payload = await _fetch_via_graphql(clean, settings.github_token)
    else:
        payload = await _fetch_via_public_rest(clean)

    _MEMORY_CACHE[cache_key] = (time.monotonic(), payload)

    today_key = datetime.now(timezone.utc).date().isoformat()
    existing = (
        db.query(GitHubSnapshot)
        .filter(
            GitHubSnapshot.username == payload["username"],
            GitHubSnapshot.snapshot_date == today_key,
        )
        .first()
    )
    if existing:
        existing.total_contributions = payload.get("total_contributions")
        existing.public_repos = payload.get("public_repos", 0)
        existing.total_stars = payload.get("total_stars", 0)
        existing.current_streak = payload.get("current_streak")
        existing.longest_streak = payload.get("longest_streak")
        existing.pull_requests_merged = payload.get("pull_requests_merged")
        existing.payload = payload
        existing.synced_at = datetime.now(timezone.utc)
    else:
        db.add(
            GitHubSnapshot(
                username=payload["username"],
                snapshot_date=today_key,
                total_contributions=payload.get("total_contributions"),
                public_repos=payload.get("public_repos", 0),
                total_stars=payload.get("total_stars", 0),
                current_streak=payload.get("current_streak"),
                longest_streak=payload.get("longest_streak"),
                pull_requests_merged=payload.get("pull_requests_merged"),
                payload=payload,
            )
        )
    db.commit()
    return payload


async def _fetch_via_graphql(username: str, token: str) -> dict:
    to_dt = datetime.now(timezone.utc)
    from_dt = to_dt - timedelta(days=365)

    async with httpx.AsyncClient(timeout=12.0) as client:
        resp = await client.post(
            "https://api.github.com/graphql",
            headers={
                "Authorization": f"Bearer {token}",
                "Accept": "application/json",
            },
            json={
                "query": _GRAPHQL_QUERY,
                "variables": {
                    "login": username,
                    "from": from_dt.isoformat(),
                    "to": to_dt.isoformat(),
                },
            },
        )
    if resp.status_code == 403 or resp.status_code == 429:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="GitHub GraphQL rate limit reached.",
        )
    if resp.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"GitHub GraphQL returned {resp.status_code}.",
        )

    body = resp.json()
    user = (body.get("data") or {}).get("user")
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f'GitHub user "{username}" was not found.',
        )

    repos = user.get("repositories") or {}
    repo_nodes = repos.get("nodes") or []
    total_stars = sum(r.get("stargazerCount", 0) for r in repo_nodes)
    total_forks = sum(r.get("forkCount", 0) for r in repo_nodes)
    langs: dict[str, int] = {}
    top_repos = []
    for r in repo_nodes[:10]:
        lang = (r.get("primaryLanguage") or {}).get("name")
        if lang:
            langs[lang] = langs.get(lang, 0) + 1
        top_repos.append(
            {
                "name": r.get("name", ""),
                "stars": r.get("stargazerCount", 0),
                "forks": r.get("forkCount", 0),
                "openIssues": (r.get("issues") or {}).get("totalCount", 0),
                "pushedAt": r.get("pushedAt"),
                "language": lang,
                "description": r.get("description"),
            }
        )

    cc = user.get("contributionsCollection") or {}
    cal = cc.get("contributionCalendar") or {}
    daily: dict[str, int] = {}
    for w in cal.get("weeks") or []:
        for d in w.get("contributionDays") or []:
            daily[d["date"]] = d["contributionCount"]

    cur_streak, long_streak, best_day, avg_day, active_days = _compute_streaks(daily)
    today = datetime.now(timezone.utc).date()
    week_cutoff = (today - timedelta(days=6)).isoformat()
    month_cutoff = (today - timedelta(days=29)).isoformat()

    weekly_contribs = sum(v for k, v in daily.items() if k >= week_cutoff)
    monthly_contribs = sum(v for k, v in daily.items() if k >= month_cutoff)

    return {
        "username": user.get("login", username),
        "display_name": user.get("name"),
        "avatar_url": user.get("avatarUrl"),
        "bio": user.get("bio"),
        "public_repos": repos.get("totalCount", len(repo_nodes)),
        "followers": (user.get("followers") or {}).get("totalCount", 0),
        "following": (user.get("following") or {}).get("totalCount", 0),
        "total_stars": total_stars,
        "total_forks": total_forks,
        "total_contributions": cal.get("totalContributions"),
        "weekly_contributions": weekly_contribs,
        "monthly_contributions": monthly_contribs,
        "yearly_contributions": cal.get("totalContributions"),
        "current_streak": cur_streak,
        "longest_streak": long_streak,
        "most_active_day": best_day,
        "avg_contributions_per_active_day": avg_day,
        "active_days_last_year": active_days,
        "pull_requests_opened": (user.get("pullRequests") or {}).get("totalCount"),
        "pull_requests_merged": (user.get("mergedPrs") or {}).get("totalCount"),
        "issues_opened": (user.get("issues") or {}).get("totalCount"),
        "issues_closed": (user.get("closedIssues") or {}).get("totalCount"),
        "reviews_submitted": cc.get("totalPullRequestReviewContributions"),
        "language_distribution": langs,
        "daily_contributions": daily,
        "top_repositories": top_repos,
        "recent_events": [],
        "source_note": "Synced via GitHub GraphQL API.",
    }


async def _fetch_via_public_rest(username: str) -> dict:
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "CodeClashServer/1.0"}
    async with httpx.AsyncClient(timeout=12.0) as client:
        u_resp = await client.get(f"https://api.github.com/users/{username}", headers=headers)
        if u_resp.status_code == 404:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f'GitHub user "{username}" was not found.',
            )
        if u_resp.status_code in (403, 429):
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="GitHub REST rate limit reached.",
            )
        u = u_resp.json()
        r_resp = await client.get(
            f"https://api.github.com/users/{u['login']}/repos?per_page=100&sort=updated",
            headers=headers,
        )
        repos = r_resp.json() if r_resp.status_code == 200 else []

    total_stars = sum(r.get("stargazers_count", 0) for r in repos)
    total_forks = sum(r.get("forks_count", 0) for r in repos)
    langs: dict[str, int] = {}
    top_repos = []
    for r in sorted(repos, key=lambda x: x.get("stargazers_count", 0), reverse=True)[:10]:
        lang = r.get("language")
        if lang:
            langs[lang] = langs.get(lang, 0) + 1
        top_repos.append(
            {
                "name": r.get("name", ""),
                "stars": r.get("stargazers_count", 0),
                "forks": r.get("forks_count", 0),
                "openIssues": r.get("open_issues_count", 0),
                "pushedAt": r.get("pushed_at"),
                "language": lang,
                "description": r.get("description"),
            }
        )

    return {
        "username": u["login"],
        "display_name": u.get("name"),
        "avatar_url": u.get("avatar_url"),
        "bio": u.get("bio"),
        "public_repos": u.get("public_repos", 0),
        "followers": u.get("followers", 0),
        "following": u.get("following", 0),
        "total_stars": total_stars,
        "total_forks": total_forks,
        "total_contributions": None,
        "weekly_contributions": None,
        "monthly_contributions": None,
        "yearly_contributions": None,
        "current_streak": None,
        "longest_streak": None,
        "language_distribution": langs,
        "daily_contributions": {},
        "top_repositories": top_repos,
        "recent_events": [],
        "source_note": "Public REST mode (set GITHUB_TOKEN on server for GraphQL calendar & reviews).",
    }
