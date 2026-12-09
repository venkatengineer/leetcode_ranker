"use client";
import { useState } from "react";
import { NotificationHistoryItem, adminApi } from "@/lib/api";

export function NotificationsTab({
  token,
  history,
  onReload,
}: {
  token: string;
  history: NotificationHistoryItem[];
  onReload: () => void;
}) {
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [category, setCategory] = useState("general");
  const [audience, setAudience] = useState("all_active");
  const [audienceFilter, setAudienceFilter] = useState("");
  const [internalRoute, setInternalRoute] = useState("");
  const [externalUrl, setExternalUrl] = useState("");
  const [confirmed, setConfirmed] = useState(false);
  const [status, setStatus] = useState("");

  async function handleSend(e: React.FormEvent) {
    e.preventDefault();
    setStatus("");
    try {
      const res = await adminApi.sendNotification(token, {
        title,
        body,
        category,
        audience,
        audience_filter: audienceFilter || null,
        internal_route: internalRoute || null,
        external_url: externalUrl || null,
        confirmed,
      }) as { status_note: string };
      setStatus(res.status_note);
      setConfirmed(false);
      onReload();
    } catch (err) {
      setStatus(err instanceof Error ? err.message : "Broadcast failed");
    }
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form onSubmit={handleSend} className="border border-offwhite/15 bg-surface p-5 rounded space-y-3">
        <h3 className="text-xs tracking-widest text-vermilion uppercase">
          Dispatch Push Notification (FCM)
        </h3>
        {status && <p className="text-xs text-gold">{status}</p>}
        <input
          required
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Title (e.g. CODE CLASH 1.3.0 IS HERE!)"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <textarea
          required
          rows={3}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          placeholder="Notification message..."
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <div className="grid grid-cols-2 gap-3">
          <select
            value={category}
            onChange={(e) => setCategory(e.target.value)}
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          >
            <option value="general">General Announcement</option>
            <option value="app_update">App Update</option>
            <option value="maintenance">Maintenance</option>
            <option value="new_github_feature">New GitHub Feature</option>
            <option value="competition">Competition Announcement</option>
            <option value="important_notice">Important Notice</option>
          </select>
          <select
            value={audience}
            onChange={(e) => setAudience(e.target.value)}
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          >
            <option value="all_active">All Active Installations</option>
            <option value="all_registered">All Registered Installations</option>
            <option value="app_version">Specific App Version</option>
            <option value="platform">Specific Platform</option>
          </select>
        </div>
        {(audience === "app_version" || audience === "platform") && (
          <input
            value={audienceFilter}
            onChange={(e) => setAudienceFilter(e.target.value)}
            placeholder={audience === "app_version" ? "e.g. 1.3.0" : "e.g. android"}
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          />
        )}
        <input
          value={internalRoute}
          onChange={(e) => setInternalRoute(e.target.value)}
          placeholder="Internal route (github_arena | leetcode_arena | announcements | activity)"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <input
          value={externalUrl}
          onChange={(e) => setExternalUrl(e.target.value)}
          placeholder="Optional trusted HTTPS URL (e.g. GitHub Release URL)"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <label className="flex items-center gap-2 text-xs text-gold pt-1">
          <input
            type="checkbox"
            checked={confirmed}
            onChange={(e) => setConfirmed(e.target.checked)}
          />
          I confirm this notification should be broadcast to the selected audience.
        </label>
        <button className="w-full bg-vermilion text-offwhite font-bold text-xs tracking-widest py-3 rounded uppercase">
          Send Push Notification
        </button>
      </form>

      <div className="space-y-3">
        <h3 className="text-xs tracking-widest text-offwhite/60 uppercase">
          Dispatch Log ({history.length})
        </h3>
        {history.map((h) => (
          <div key={h.id} className="border border-offwhite/15 bg-surface p-4 rounded space-y-1">
            <div className="flex justify-between text-xs">
              <span className="text-gold uppercase font-bold">{h.category}</span>
              <span className="text-offwhite/60">
                Targeted {h.targeted_count} • Sent {h.sent_count} • Failed {h.failed_count}
              </span>
            </div>
            <p className="font-bold text-sm">{h.title}</p>
            <p className="text-xs text-offwhite/70">{h.status_note}</p>
          </div>
        ))}
      </div>
    </div>
  );
}
