import { AdminAnalytics } from "@/lib/api";

export function OverviewTab({
  analytics,
  health,
}: {
  analytics: AdminAnalytics | null;
  health: { status: string; database: string } | null;
}) {
  if (!analytics) {
    return <p className="text-offwhite/60 text-sm">Loading analytics...</p>;
  }

  const cards = [
    { label: "TOTAL REGISTERED", value: analytics.total_registered_installations, color: "text-offwhite" },
    { label: "ACTIVE INSTALLATIONS", value: analytics.active_installations, color: "text-clashblue" },
    { label: "DAILY ACTIVE (24H)", value: analytics.daily_active_installations, color: "text-gold" },
    { label: "MONTHLY ACTIVE (30D)", value: analytics.monthly_active_installations, color: "text-offwhite" },
    { label: "NEW IN 24H", value: analytics.new_installations_24h, color: "text-vermilion" },
    { label: "ERROR EVENTS", value: analytics.error_events_total, color: "text-vermilion" },
  ];

  const versionEntries = Object.entries(analytics.version_distribution);
  const platformEntries = Object.entries(analytics.platform_distribution);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3 border border-offwhite/15 bg-surface p-4 rounded">
        <div>
          <p className="text-xs tracking-widest text-offwhite/60 uppercase">
            Server Health & Telemetry
          </p>
          <p className="text-sm font-semibold mt-1">
            API: <span className="text-gold uppercase">{health?.status || "unknown"}</span>
            {"  //  "}
            DB: <span className="text-clashblue uppercase">{health?.database || "unknown"}</span>
          </p>
        </div>
        <p className="text-xs text-offwhite/50">
          Note: Installation counts reflect registered app instances, not unique human users or APK downloads.
        </p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        {cards.map((c) => (
          <div key={c.label} className="border border-offwhite/15 bg-surface p-4 rounded">
            <p className="text-[11px] tracking-widest text-offwhite/60">{c.label}</p>
            <p className={`text-4xl font-bold mt-2 ${c.color}`}>{c.value}</p>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div className="border border-offwhite/15 bg-surface p-4 rounded">
          <h3 className="text-xs tracking-widest text-gold uppercase mb-3">
            Version Distribution
          </h3>
          {versionEntries.length === 0 ? (
            <p className="text-sm text-offwhite/50">No installations registered yet.</p>
          ) : (
            <div className="space-y-2">
              {versionEntries.map(([ver, cnt]) => (
                <div key={ver} className="flex items-center justify-between text-sm bg-card px-3 py-2 rounded">
                  <span>v{ver}</span>
                  <span className="font-bold text-gold">{cnt}</span>
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="border border-offwhite/15 bg-surface p-4 rounded">
          <h3 className="text-xs tracking-widest text-clashblue uppercase mb-3">
            Platform Distribution
          </h3>
          {platformEntries.length === 0 ? (
            <p className="text-sm text-offwhite/50">No platform telemetry yet.</p>
          ) : (
            <div className="space-y-2">
              {platformEntries.map(([plat, cnt]) => (
                <div key={plat} className="flex items-center justify-between text-sm bg-card px-3 py-2 rounded">
                  <span className="uppercase">{plat}</span>
                  <span className="font-bold text-clashblue">{cnt}</span>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>

      <div className="border border-offwhite/15 bg-surface p-4 rounded">
        <h3 className="text-xs tracking-widest text-vermilion uppercase mb-3">
          Daily Registration Growth (14 Days)
        </h3>
        {analytics.installation_growth.length === 0 ? (
          <p className="text-sm text-offwhite/50">No registration growth recorded yet.</p>
        ) : (
          <div className="flex items-end gap-2 h-32">
            {analytics.installation_growth.map((g) => (
              <div key={g.date} className="flex-1 flex flex-col items-center gap-1">
                <span className="text-[11px] text-gold font-semibold">{g.count}</span>
                <div
                  className="w-full bg-vermilion rounded-t"
                  style={{ height: `${Math.max(12, Math.min(96, g.count * 18))}px` }}
                />
                <span className="text-[10px] text-offwhite/50">{g.date.slice(5)}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
