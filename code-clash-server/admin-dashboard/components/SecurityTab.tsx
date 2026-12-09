"use client";
import { useState } from "react";
import { AuditLogItem, adminApi } from "@/lib/api";

export function SecurityTab({
  token,
  logs,
}: {
  token: string;
  logs: AuditLogItem[];
}) {
  const [secret, setSecret] = useState("");
  const [uri, setUri] = useState("");
  const [code, setCode] = useState("");
  const [msg, setMsg] = useState("");

  async function start2fa() {
    const res = await adminApi.setup2fa(token);
    setSecret(res.secret);
    setUri(res.otpauth_uri);
  }

  async function confirm2fa(e: React.FormEvent) {
    e.preventDefault();
    const res = await adminApi.enable2fa(token, code);
    setMsg(res.totp_enabled ? "2FA TOTP enabled successfully!" : "Failed");
  }

  return (
    <div className="space-y-6">
      <div className="border border-offwhite/15 bg-surface p-5 rounded space-y-3 max-w-xl">
        <h3 className="text-xs tracking-widest text-gold uppercase">
          Two-Factor Authentication (TOTP)
        </h3>
        {msg && <p className="text-xs text-gold">{msg}</p>}
        <button
          onClick={start2fa}
          className="bg-clashblue text-obsidian font-bold text-xs tracking-wider px-4 py-2 rounded uppercase"
        >
          Generate TOTP Secret
        </button>
        {secret && (
          <form onSubmit={confirm2fa} className="space-y-2 pt-2">
            <p className="text-xs font-mono bg-obsidian p-2 rounded">Secret: {secret}</p>
            <p className="text-[11px] text-offwhite/60 break-all">{uri}</p>
            <div className="flex gap-2">
              <input
                value={code}
                onChange={(e) => setCode(e.target.value)}
                placeholder="6-digit TOTP code"
                className="bg-obsidian border border-offwhite/20 px-3 py-2 text-sm rounded"
              />
              <button className="bg-vermilion text-offwhite font-bold text-xs px-4 py-2 rounded">
                Verify & Enable
              </button>
            </div>
          </form>
        )}
      </div>

      <div className="border border-offwhite/15 bg-surface rounded overflow-x-auto">
        <h3 className="text-xs tracking-widest text-offwhite/60 uppercase p-4 border-b border-offwhite/15">
          Administrator Audit Log
        </h3>
        <table className="w-full text-left text-xs">
          <thead className="border-b border-offwhite/10 text-offwhite/60 uppercase">
            <tr>
              <th className="p-3">Time</th>
              <th className="p-3">Actor</th>
              <th className="p-3">Action</th>
              <th className="p-3">Target</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-offwhite/10">
            {logs.map((l) => (
              <tr key={l.id}>
                <td className="p-3 text-offwhite/60">
                  {new Date(l.created_at).toLocaleString()}
                </td>
                <td className="p-3 font-semibold">{l.actor}</td>
                <td className="p-3 text-gold">{l.action}</td>
                <td className="p-3 font-mono">{l.target || "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
