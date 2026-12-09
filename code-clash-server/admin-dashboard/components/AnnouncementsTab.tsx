"use client";
import { useState } from "react";
import { AnnouncementItem, adminApi } from "@/lib/api";

export function AnnouncementsTab({
  token,
  items,
  onReload,
}: {
  token: string;
  items: AnnouncementItem[];
  onReload: () => void;
}) {
  const [title, setTitle] = useState("");
  const [summary, setSummary] = useState("");
  const [body, setBody] = useState("");
  const [category, setCategory] = useState("general");
  const [priority, setPriority] = useState("normal");
  const [externalUrl, setExternalUrl] = useState("");
  const [internalRoute, setInternalRoute] = useState("");
  const [versionTag, setVersionTag] = useState("");
  const [error, setError] = useState("");

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    try {
      await adminApi.createAnnouncement(token, {
        title,
        summary,
        body,
        category,
        priority,
        external_url: externalUrl || null,
        internal_route: internalRoute || null,
        version_tag: versionTag || null,
        is_published: true,
      });
      setTitle("");
      setSummary("");
      setBody("");
      setExternalUrl("");
      setInternalRoute("");
      setVersionTag("");
      onReload();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to publish");
    }
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <form onSubmit={handleCreate} className="border border-offwhite/15 bg-surface p-5 rounded space-y-3">
        <h3 className="text-xs tracking-widest text-gold uppercase">
          Publish Official Announcement
        </h3>
        {error && <p className="text-xs text-vermilion">{error}</p>}
        <input
          required
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Title (e.g. CODE CLASH 1.3.0 IS HERE!)"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <input
          required
          value={summary}
          onChange={(e) => setSummary(e.target.value)}
          placeholder="Short summary"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <textarea
          required
          rows={4}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          placeholder="Full announcement body..."
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <div className="grid grid-cols-2 gap-3">
          <select
            value={category}
            onChange={(e) => setCategory(e.target.value)}
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          >
            <option value="general">General</option>
            <option value="feature_release">Feature Release</option>
            <option value="maintenance">Maintenance</option>
            <option value="competition">Competition</option>
            <option value="important_notice">Important Notice</option>
            <option value="app_update">App Update</option>
          </select>
          <select
            value={priority}
            onChange={(e) => setPriority(e.target.value)}
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          >
            <option value="low">Low Priority</option>
            <option value="normal">Normal Priority</option>
            <option value="high">High Priority</option>
            <option value="critical">Critical</option>
          </select>
        </div>
        <div className="grid grid-cols-2 gap-3">
          <input
            value={internalRoute}
            onChange={(e) => setInternalRoute(e.target.value)}
            placeholder="Internal route (e.g. github_arena)"
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          />
          <input
            value={versionTag}
            onChange={(e) => setVersionTag(e.target.value)}
            placeholder="Version tag (e.g. 1.3.0)"
            className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
          />
        </div>
        <input
          value={externalUrl}
          onChange={(e) => setExternalUrl(e.target.value)}
          placeholder="Trusted HTTPS external URL (github.com / leetcode.com)"
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        />
        <button className="w-full bg-vermilion text-offwhite font-bold text-xs tracking-widest py-3 rounded uppercase">
          Publish Announcement
        </button>
      </form>

      <div className="space-y-3">
        <h3 className="text-xs tracking-widest text-offwhite/60 uppercase">
          Published & Archived ({items.length})
        </h3>
        {items.map((a) => (
          <div key={a.id} className="border border-offwhite/15 bg-surface p-4 rounded space-y-2">
            <div className="flex items-center justify-between text-xs">
              <span className="text-gold uppercase font-bold">{a.category}</span>
              <span className="text-offwhite/50">Reads: {a.read_count}</span>
            </div>
            <p className="font-bold">{a.title}</p>
            <p className="text-xs text-offwhite/70">{a.summary}</p>
            <div className="flex gap-2 pt-1">
              <button
                onClick={async () => {
                  await adminApi.archiveAnnouncement(token, a.id, !a.is_archived);
                  onReload();
                }}
                className="text-xs border border-offwhite/20 px-2.5 py-1 rounded"
              >
                {a.is_archived ? "Unarchive" : "Archive"}
              </button>
              <button
                onClick={async () => {
                  await adminApi.deleteAnnouncement(token, a.id);
                  onReload();
                }}
                className="text-xs border border-vermilion/60 text-vermilion px-2.5 py-1 rounded"
              >
                Delete
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
