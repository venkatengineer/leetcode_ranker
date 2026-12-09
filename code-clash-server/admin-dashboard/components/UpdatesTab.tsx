"use client";
import { useEffect, useState } from "react";
import { UpdateConfig, adminApi } from "@/lib/api";

export function UpdatesTab({
  token,
  config,
  onReload,
}: {
  token: string;
  config: UpdateConfig | null;
  onReload: () => void;
}) {
  const [form, setForm] = useState<UpdateConfig>({
    latest_version: "1.3.0",
    minimum_supported_version: "1.0.0",
    release_title: "CODE CLASH 1.3.0",
    release_notes: "",
    github_release_url: "https://github.com/venkatengineer/leetcode_ranker/releases",
    apk_download_url: "",
    is_mandatory: false,
  });
  const [savedMsg, setSavedMsg] = useState("");

  useEffect(() => {
    if (config) setForm(config);
  }, [config]);

  async function handleSave(e: React.FormEvent) {
    e.preventDefault();
    setSavedMsg("");
    await adminApi.saveUpdates(token, form);
    setSavedMsg("Release update configuration saved.");
    onReload();
  }

  return (
    <form onSubmit={handleSave} className="max-w-2xl border border-offwhite/15 bg-surface p-5 rounded space-y-4">
      <h3 className="text-xs tracking-widest text-gold uppercase">
        APK Release & Update Management
      </h3>
      {savedMsg && <p className="text-xs text-gold">{savedMsg}</p>}
      <div className="grid grid-cols-2 gap-3">
        <div>
          <label className="text-[11px] text-offwhite/60">Latest Version</label>
          <input
            required
            value={form.latest_version}
            onChange={(e) => setForm({ ...form, latest_version: e.target.value })}
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
          />
        </div>
        <div>
          <label className="text-[11px] text-offwhite/60">Minimum Supported Version</label>
          <input
            required
            value={form.minimum_supported_version}
            onChange={(e) => setForm({ ...form, minimum_supported_version: e.target.value })}
            className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
          />
        </div>
      </div>
      <div>
        <label className="text-[11px] text-offwhite/60">Release Title</label>
        <input
          required
          value={form.release_title}
          onChange={(e) => setForm({ ...form, release_title: e.target.value })}
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
        />
      </div>
      <div>
        <label className="text-[11px] text-offwhite/60">Release Notes</label>
        <textarea
          required
          rows={4}
          value={form.release_notes}
          onChange={(e) => setForm({ ...form, release_notes: e.target.value })}
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
        />
      </div>
      <div>
        <label className="text-[11px] text-offwhite/60">GitHub Release URL</label>
        <input
          required
          value={form.github_release_url}
          onChange={(e) => setForm({ ...form, github_release_url: e.target.value })}
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
        />
      </div>
      <div>
        <label className="text-[11px] text-offwhite/60">Direct APK Download URL</label>
        <input
          value={form.apk_download_url}
          onChange={(e) => setForm({ ...form, apk_download_url: e.target.value })}
          className="w-full bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded mt-1"
        />
      </div>
      <label className="flex items-center gap-2 text-xs">
        <input
          type="checkbox"
          checked={form.is_mandatory}
          onChange={(e) => setForm({ ...form, is_mandatory: e.target.checked })}
        />
        Mark this update as mandatory
      </label>
      <button className="bg-vermilion text-offwhite font-bold text-xs tracking-widest px-6 py-3 rounded uppercase">
        Save Release Config
      </button>
    </form>
  );
}
