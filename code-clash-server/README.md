# CODE CLASH Self-Hosted Server & Admin Dashboard

Self-hosted backend (`FastAPI` + `PostgreSQL` + `Alembic`), administrator console (`Next.js` + `TypeScript` + `Tailwind CSS`), automatic HTTPS reverse proxy (`Caddy`), anonymous installation analytics, official announcements, Firebase Cloud Messaging (FCM) dispatch, GitHub GraphQL analytics proxy, and GitHub Releases APK update management.

## Architecture

- `backend/` — FastAPI REST API (`/api/v1/*`), SQLAlchemy 2.0, Alembic migrations, JWT + optional TOTP 2FA admin auth, rate limiter, server-side GitHub GraphQL proxy, Firebase Admin SDK dispatcher.
- `admin-dashboard/` — Next.js App Router administrator portal for `CODE CLASH` owner.
- `caddy/Caddyfile` — Automatic TLS/HTTPS reverse proxy for API and Admin subdomains.
- `scripts/` — PostgreSQL backup and restore scripts.

## Quick VPS Deployment (Linux + Docker)

1. Copy environment template and configure strong secrets:
   ```bash
   cp .env.example .env
   chmod +x scripts/backup.sh scripts/restore.sh
   ```
2. Place your Firebase Admin SDK service account JSON at `./secrets/firebase-service-account.json` (if using FCM push notifications).
3. Point DNS `A` records for `api.your-domain.com` and `admin.your-domain.com` to your VPS IP and update `caddy/Caddyfile` + `.env`.
4. Launch the stack:
   ```bash
   docker compose up -d --build
   ```
   The backend container runs `alembic upgrade head` automatically before starting Uvicorn.

## Database Migrations

```bash
cd backend
alembic upgrade head
```

## Backup & Restore

```bash
./scripts/backup.sh ./backups
./scripts/restore.sh ./backups/codeclash_YYYYMMDDTHHMMSSZ.sql.gz
```

## Monitoring

- Health endpoint: `GET /api/v1/health` (verifies database connectivity).
- OpenAPI docs: `https://api.your-domain.com/docs`.
- Admin Audit Log: viewable in the **Security & Audit** tab of the Admin Dashboard or `GET /api/v1/admin/audit-logs`.

## API Contract Summary

- `POST /api/v1/installations/register` — Register anonymous installation UUID, app version, platform, optional FCM token.
- `POST /api/v1/installations/heartbeat` — Refresh active timestamp & token.
- `POST /api/v1/analytics/event` — Record non-PII analytics event (honors `analytics_opt_out`).
- `GET /api/v1/announcements` — List published, non-archived announcements.
- `POST /api/v1/announcements/{id}/read` — Record read receipt per installation.
- `GET /api/v1/updates/check?version=1.3.0` — Compare client version against latest & minimum supported APK release.
- `GET /api/v1/github/profile/{username}` — Server-side GitHub GraphQL/REST profile & contribution calendar proxy.
- `GET /api/v1/github/analytics/{username}` — Profile + stored daily snapshots.
- `GET /api/v1/github/leaderboard` — Sorted multi-user leaderboard.
- `POST /api/v1/admin/login` — Admin login (JWT + optional TOTP 2FA).
- `GET /api/v1/admin/analytics` — Real DB installation, DAU/MAU, version & platform analytics.
- `GET /api/v1/admin/installations` / `PATCH /api/v1/admin/installations/{id}/deactivate`
- `POST|PUT|DELETE /api/v1/admin/announcements`
- `POST /api/v1/admin/notifications/send` — Confirmed FCM broadcast with trusted domain validation.
- `GET|PUT /api/v1/admin/updates` — Manage APK release metadata.
