from datetime import datetime
from typing import Any, Literal
from pydantic import BaseModel, Field


class InstallationRegisterIn(BaseModel):
    installation_id: str = Field(..., min_length=8, max_length=64)
    app_version: str = Field(..., min_length=1, max_length=32)
    platform: str = Field(..., min_length=1, max_length=32)
    os_version: str | None = Field(default=None, max_length=128)
    fcm_token: str | None = None
    analytics_opt_out: bool = False


class InstallationHeartbeatIn(BaseModel):
    installation_id: str = Field(..., min_length=8, max_length=64)
    app_version: str = Field(..., min_length=1, max_length=32)
    platform: str = Field(..., min_length=1, max_length=32)
    fcm_token: str | None = None
    analytics_opt_out: bool = False


class InstallationOut(BaseModel):
    installation_id: str
    app_version: str
    platform: str
    os_version: str | None
    has_fcm_token: bool
    analytics_opt_out: bool
    is_active: bool
    first_registered_at: datetime
    last_active_at: datetime
    last_heartbeat_at: datetime | None


class AnalyticsEventIn(BaseModel):
    installation_id: str = Field(..., min_length=8, max_length=64)
    event_name: str = Field(..., min_length=1, max_length=80)
    properties: dict[str, Any] = Field(default_factory=dict)


class AnnouncementIn(BaseModel):
    title: str = Field(..., min_length=2, max_length=200)
    summary: str = Field(..., min_length=2, max_length=400)
    body: str = Field(..., min_length=2)
    category: Literal[
        "general",
        "feature_release",
        "maintenance",
        "competition",
        "important_notice",
        "app_update",
    ] = "general"
    priority: Literal["low", "normal", "high", "critical"] = "normal"
    image_url: str | None = None
    external_url: str | None = None
    internal_route: str | None = None
    version_tag: str | None = None
    is_published: bool = True
    scheduled_at: datetime | None = None


class AnnouncementOut(BaseModel):
    id: str
    title: str
    summary: str
    body: str
    category: str
    priority: str
    image_url: str | None
    external_url: str | None
    internal_route: str | None
    version_tag: str | None
    is_published: bool
    is_archived: bool
    scheduled_at: datetime | None
    published_at: datetime
    read_count: int = 0


class AnnouncementReadIn(BaseModel):
    installation_id: str = Field(..., min_length=8, max_length=64)


class UpdateConfigIn(BaseModel):
    latest_version: str = Field(..., min_length=1, max_length=32)
    minimum_supported_version: str = Field(..., min_length=1, max_length=32)
    release_title: str = Field(..., min_length=1, max_length=200)
    release_notes: str = Field(..., min_length=1)
    github_release_url: str = Field(..., min_length=1)
    apk_download_url: str = ""
    is_mandatory: bool = False


class UpdateCheckOut(BaseModel):
    current_version: str
    latest_version: str
    minimum_supported_version: str
    release_title: str
    release_notes: str
    github_release_url: str
    apk_download_url: str
    is_mandatory: bool
    update_available: bool
    published_at: datetime


class AdminLoginIn(BaseModel):
    username: str
    password: str
    totp_code: str | None = None


class AdminTokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"
    username: str
    totp_enabled: bool


class NotificationSendIn(BaseModel):
    title: str = Field(..., min_length=2, max_length=160)
    body: str = Field(..., min_length=2)
    category: Literal[
        "general",
        "app_update",
        "maintenance",
        "new_github_feature",
        "competition",
        "important_notice",
    ] = "general"
    audience: Literal[
        "all_active",
        "all_registered",
        "app_version",
        "platform",
    ] = "all_active"
    audience_filter: str | None = None
    internal_route: str | None = None
    external_url: str | None = None
    confirmed: bool = False


class NotificationSendOut(BaseModel):
    id: int
    targeted_count: int
    sent_count: int
    failed_count: int
    status_note: str
    created_at: datetime
