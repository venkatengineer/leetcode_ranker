"use client";
import { useCallback, useEffect, useState } from "react";
import {
  AdminAnalytics,
  AnnouncementItem,
  AuditLogItem,
  InstallationRow,
  NotificationHistoryItem,
  UpdateConfig,
  adminApi,
} from "@/lib/api";
import { AnnouncementsTab } from "@/components/AnnouncementsTab";
import { InstallationsTab } from "@/components/InstallationsTab";
import { NotificationsTab } from "@/components/NotificationsTab";
import { OverviewTab } from "@/components/OverviewTab";
import { SecurityTab } from "@/components/SecurityTab";
import { UpdatesTab } from "@/components/UpdatesTab";

type TabKey =
  | "overview"
  | "installations"
  | "announcements"
  | "notifications"
  | "updates"
  | "security";

export default function AdminDashboardPage() {
  const [token, setToken] = useState<string | null>(null);
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [totpCode, setTotpCode] = useState("");
  const [loginError, setLoginError] = useState("");

  const [tab, setTab] = useState<TabKey>("overview");
  const [health, setHealth] = useState<{ status: string; database: string } | null>(null);
  const [analytics, setAnalytics] = useState<AdminAnalytics | null>(null);
  const [installations, setInstallations] = useState<InstallationRow[]>([]);
  const [announcements, setAnnouncements] = useState<AnnouncementItem[]>([]);
  const [notifications, setNotifications] = useState<NotificationHistoryItem[]>([]);
  const [updates, setUpdates] = useState<UpdateConfig | null>(null);
  const [auditLogs, setAuditLogs] = useState<AuditLogItem[]>([]);
  const [refreshing, setRefreshing] = useState(false);
  const [lastRefreshed, setLastRefreshed] = useState<string>("");

  useEffect(() => {
    const saved = window.sessionStorage.getItem("cc_admin_token");
    if (saved) setToken(saved);
  }, []);

  const loadAll = useCallback(async (authToken: string) => {
    setRefreshing(true);
    try {
      const [h, a, inst, ann, notif, upd, logs] = await Promise.all([
        adminApi.health(),
        adminApi.analytics(authToken),
        adminApi.installations(authToken),
        adminApi.announcements(authToken),
        adminApi.notificationHistory(authToken),
        adminApi.getUpdates(authToken),
        adminApi.auditLogs(authToken),
      ]);
      setHealth(h);
      setAnalytics(a);
      setInstallations(inst);
      setAnnouncements(ann);
      setNotifications(notif);
      setUpdates(upd);
      setAuditLogs(logs);
      setLastRefreshed(new Date().toLocaleTimeString());
    } finally {
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    if (!token) return;
    loadAll(token).catch(() => {
      window.sessionStorage.removeItem("cc_admin_token");
      setToken(null);
    });
    const timer = window.setInterval(() => {
      loadAll(token).catch(() => {});
    }, 10000);
    return () => window.clearInterval(timer);
  }, [token, loadAll]);

  async function handleLogin(e: React.FormEvent) {
    e.preventDefault();
    setLoginError("");
    try {
      const res = await adminApi.login(username, password, totpCode || undefined);
      window.sessionStorage.setItem("cc_admin_token", res.access_token);
      setToken(res.access_token);
    } catch (err) {
      setLoginError(err instanceof Error ? err.message : "Login failed");
    }
  }

  if (!token) {
    return (
      <main className="min-h-screen flex items-center justify-center p-6">
        <form
          onSubmit={handleLogin}
          className="w-full max-w-md border border-offwhite/20 bg-surface p-7 rounded space-y-4"
        >
          <div className="border-l-4 border-vermilion pl-3">
            <h1 className="text-3xl font-black tracking-wider">
              CODE <span className="text-gold">CLASH</span>
            </h1>
            <p className="text-xs tracking-widest text-offwhite/60 uppercase">
              Administrator Control Console
            </p>
          </div>
          {loginError && <p className="text-xs text-vermilion">{loginError}</p>}
          <input
            required
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            placeholder="Admin Username"
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2.5 text-sm rounded"
          />
          <input
            required
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Password"
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2.5 text-sm rounded"
          />
          <input
            value={totpCode}
            onChange={(e) => setTotpCode(e.target.value)}
            placeholder="2FA TOTP Code (if enabled)"
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2.5 text-sm rounded"
          />
          <button className="w-full bg-vermilion text-offwhite font-bold text-xs tracking-widest py-3 rounded uppercase">
            Authenticate
          </button>
        </form>
      </main>
    );
  }

  const tabs: { key: TabKey; label: string }[] = [
    { key: "overview", label: "Overview" },
    { key: "installations", label: "Installations" },
    { key: "announcements", label: "Announcements" },
    { key: "notifications", label: "Push Notifications" },
    { key: "updates", label: "App Updates" },
    { key: "security", label: "Security & Audit" },
  ];

  return (
    <div className="min-h-screen flex flex-col">
      <header className="border-b border-offwhite/15 bg-surface px-6 py-4 flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="w-1.5 h-8 bg-vermilion" />
          <div>
            <h1 className="text-xl font-black tracking-wider">
              CODE <span className="text-gold">CLASH</span> // ADMIN
            </h1>
            <p className="text-[11px] tracking-widest text-offwhite/50 uppercase">
              Community Operations & Release Control
            </p>
          </div>
        </div>
        <div className="flex items-center gap-3">
          {lastRefreshed && (
            <span className="text-[11px] text-offwhite/50">
              Synced {lastRefreshed}
            </span>
          )}
          <button
            onClick={() => token && loadAll(token)}
            disabled={refreshing}
            className="text-xs border border-clashblue/60 text-clashblue px-3 py-1.5 rounded hover:bg-clashblue/10 disabled:opacity-50"
          >
            {refreshing ? "Refreshing..." : "Refresh"}
          </button>
          <button
            onClick={() => {
              window.sessionStorage.removeItem("cc_admin_token");
              setToken(null);
            }}
            className="text-xs border border-offwhite/20 px-3 py-1.5 rounded hover:border-vermilion"
          >
            Sign Out
          </button>
        </div>
      </header>

      <nav className="border-b border-offwhite/10 bg-surface px-6 flex gap-2 overflow-x-auto">
        {tabs.map((t) => (
          <button
            key={t.key}
            onClick={() => {
              setTab(t.key);
              if (token) loadAll(token).catch(() => {});
            }}
            className={`px-4 py-3 text-xs tracking-wider uppercase font-semibold border-b-2 whitespace-nowrap ${
              tab === t.key
                ? "border-vermilion text-offwhite"
                : "border-transparent text-offwhite/50 hover:text-offwhite"
            }`}
          >
            {t.label}
          </button>
        ))}
      </nav>

      <main className="flex-1 p-6 max-w-7xl w-full mx-auto">
        {tab === "overview" && <OverviewTab analytics={analytics} health={health} />}
        {tab === "installations" && (
          <InstallationsTab
            token={token}
            rows={installations}
            onReload={async (s, p) => {
              setInstallations(await adminApi.installations(token, s, p));
            }}
          />
        )}
        {tab === "announcements" && (
          <AnnouncementsTab
            token={token}
            items={announcements}
            onReload={async () => {
              setAnnouncements(await adminApi.announcements(token));
            }}
          />
        )}
        {tab === "notifications" && (
          <NotificationsTab
            token={token}
            history={notifications}
            onReload={async () => {
              setNotifications(await adminApi.notificationHistory(token));
            }}
          />
        )}
        {tab === "updates" && (
          <UpdatesTab
            token={token}
            config={updates}
            onReload={async () => {
              setUpdates(await adminApi.getUpdates(token));
            }}
          />
        )}
        {tab === "security" && <SecurityTab token={token} logs={auditLogs} />}
      </main>
    </div>
  );
}
