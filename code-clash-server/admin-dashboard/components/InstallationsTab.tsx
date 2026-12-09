"use client";
import { useState } from "react";
import { InstallationRow, adminApi } from "@/lib/api";

export function InstallationsTab({
  token,
  rows,
  onReload,
}: {
  token: string;
  rows: InstallationRow[];
  onReload: (search: string, platform: string) => void;
}) {
  const [search, setSearch] = useState("");
  const [platform, setPlatform] = useState("");

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap gap-3 items-center">
        <input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder="Search installation ID or version..."
          className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded flex-1 min-w-[200px]"
        />
        <select
          value={platform}
          onChange={(e) => setPlatform(e.target.value)}
          className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
        >
          <option value="">All Platforms</option>
          <option value="android">Android</option>
          <option value="ios">iOS</option>
          <option value="linux">Linux</option>
          <option value="web">Web</option>
        </select>
        <button
          onClick={() => onReload(search, platform)}
          className="bg-clashblue text-obsidian font-bold text-xs tracking-wider px-4 py-2.5 rounded uppercase"
        >
          Filter
        </button>
      </div>

      <div className="overflow-x-auto border border-offwhite/15 rounded bg-surface">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-offwhite/15 text-[11px] tracking-widest text-offwhite/60 uppercase">
            <tr>
              <th className="p-3">Installation ID</th>
              <th className="p-3">Platform</th>
              <th className="p-3">Version</th>
              <th className="p-3">FCM</th>
              <th className="p-3">Last Active</th>
              <th className="p-3">Status</th>
              <th className="p-3">Action</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-offwhite/10">
            {rows.map((r) => (
              <tr key={r.installation_id}>
                <td className="p-3 font-mono text-xs">{r.installation_id}</td>
                <td className="p-3 uppercase text-xs">{r.platform}</td>
                <td className="p-3 text-xs">v{r.app_version}</td>
                <td className="p-3 text-xs">
                  {r.has_fcm_token ? (
                    <span className="text-gold">REGISTERED</span>
                  ) : (
                    <span className="text-offwhite/40">NONE</span>
                  )}
                </td>
                <td className="p-3 text-xs text-offwhite/70">
                  {new Date(r.last_active_at).toLocaleString()}
                </td>
                <td className="p-3 text-xs">
                  {r.is_active ? (
                    <span className="text-clashblue font-semibold">ACTIVE</span>
                  ) : (
                    <span className="text-vermilion font-semibold">DEACTIVATED</span>
                  )}
                </td>
                <td className="p-3">
                  <button
                    onClick={async () => {
                      await adminApi.setInstallationActive(
                        token,
                        r.installation_id,
                        !r.is_active
                      );
                      onReload(search, platform);
                    }}
                    className="text-xs border border-offwhite/25 px-2.5 py-1 rounded hover:border-vermilion"
                  >
                    {r.is_active ? "Deactivate" : "Reactivate"}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
