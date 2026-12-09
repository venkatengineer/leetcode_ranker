const API_BASE =
  process.env.NEXT_PUBLIC_API_URL?.replace(/\/$/, "") || "http://localhost:8000";

export interface AdminAnalytics {
  total_registered_installations: number;
  active_installations: number;
  daily_active_installations: number;
  monthly_active_installations: number;
  new_installations_24h: number;
  version_distribution: Record<string, number>;
  platform_distribution: Record<string, number>;
  installation_growth: { date: string; count: number }[];
  error_events_total: number;
  server_time: string;
}

export interface InstallationRow {
  installation_id: string;
  app_version: string;
  platform: string;
  os_version: string | null;
  has_fcm_token: boolean;
  analytics_opt_out: boolean;
  is_active: boolean;
  first_registered_at: string;
  last_active_at: string;
  last_heartbeat_at: string | null;
}

export interface AnnouncementItem {
  id: string;
  title: string;
  summary: string;
  body: string;
  category: string;
  priority: string;
  image_url: string | null;
  external_url: string | null;
  internal_route: string | null;
  version_tag: string | null;
  is_published: boolean;
  is_archived: boolean;
  scheduled_at: string | null;
  published_at: string;
  read_count: number;
}

export interface UpdateConfig {
  latest_version: string;
  minimum_supported_version: string;
  release_title: string;
  release_notes: string;
  github_release_url: string;
  apk_download_url: string;
  is_mandatory: boolean;
  published_at?: string;
}

export interface NotificationHistoryItem {
  id: number;
  title: string;
  body: string;
  category: string;
  audience: string;
  targeted_count: number;
  sent_count: number;
  failed_count: number;
  status_note: string;
  created_at: string;
}

export interface AuditLogItem {
  id: number;
  actor: string;
  action: string;
  target: string;
  details: Record<string, unknown>;
  created_at: string;
}

async function apiFetch<T>(
  path: string,
  token: string | null,
  init: RequestInit = {}
): Promise<T> {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(init.headers as Record<string, string> | undefined),
  };
  if (token) {
    headers["Authorization"] = `Bearer ${token}`;
  }

  const res = await fetch(`${API_BASE}${path}`, {
    ...init,
    cache: "no-store",
    headers,
  });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.detail || `Request failed (${res.status})`);
  }
  return res.json() as Promise<T>;
}

export const adminApi = {
  health: () => apiFetch<{ status: string; database: string }>("/api/v1/health", null),
  login: (username: string, password: string, totp_code?: string) =>
    apiFetch<{ access_token: string; username: string; totp_enabled: boolean }>(
      "/api/v1/admin/login",
      null,
      {
        method: "POST",
        body: JSON.stringify({ username, password, totp_code: totp_code || null }),
      }
    ),
  analytics: (token: string) =>
    apiFetch<AdminAnalytics>("/api/v1/admin/analytics", token),
  installations: (token: string, search = "", platform = "") =>
    apiFetch<InstallationRow[]>(
      `/api/v1/admin/installations?search=${encodeURIComponent(search)}&platform=${encodeURIComponent(platform)}`,
      token
    ),
  setInstallationActive: (token: string, id: string, active: boolean) =>
    apiFetch(
      `/api/v1/admin/installations/${encodeURIComponent(id)}/deactivate?active=${active}`,
      token,
      { method: "PATCH" }
    ),
  announcements: (token: string) =>
    apiFetch<AnnouncementItem[]>("/api/v1/admin/announcements", token),
  createAnnouncement: (token: string, payload: Record<string, unknown>) =>
    apiFetch<AnnouncementItem>("/api/v1/admin/announcements", token, {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  archiveAnnouncement: (token: string, id: string, archived: boolean) =>
    apiFetch(
      `/api/v1/admin/announcements/${encodeURIComponent(id)}/archive?archived=${archived}`,
      token,
      { method: "POST" }
    ),
  deleteAnnouncement: (token: string, id: string) =>
    apiFetch(`/api/v1/admin/announcements/${encodeURIComponent(id)}`, token, {
      method: "DELETE",
    }),
  sendNotification: (token: string, payload: Record<string, unknown>) =>
    apiFetch("/api/v1/admin/notifications/send", token, {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  notificationHistory: (token: string) =>
    apiFetch<NotificationHistoryItem[]>("/api/v1/admin/notifications/history", token),
  getUpdates: (token: string) =>
    apiFetch<UpdateConfig>("/api/v1/admin/updates", token),
  saveUpdates: (token: string, payload: UpdateConfig) =>
    apiFetch("/api/v1/admin/updates", token, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),
  auditLogs: (token: string) =>
    apiFetch<AuditLogItem[]>("/api/v1/admin/audit-logs", token),
  setup2fa: (token: string) =>
    apiFetch<{ secret: string; otpauth_uri: string }>("/api/v1/admin/2fa/setup", token, {
      method: "POST",
    }),
  enable2fa: (token: string, code: string) =>
    apiFetch<{ totp_enabled: boolean }>(
      `/api/v1/admin/2fa/enable?code=${encodeURIComponent(code)}`,
      token,
      { method: "POST" }
    ),
};
