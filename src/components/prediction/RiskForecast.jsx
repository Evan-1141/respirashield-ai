'use client';

import { useState } from 'react';
import { Clock3, Loader2 } from 'lucide-react';
import { getRiskForecast } from '@/lib/api';

export default function RiskForecast({ formData }) {
  const [horizon, setHorizon] = useState(24);
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);

  async function loadForecast(nextHorizon = horizon) {
    setHorizon(nextHorizon); setLoading(true);
    try { setResult(await getRiskForecast(formData, nextHorizon)); }
    catch (error) { setResult({ error: error.message }); }
    finally { setLoading(false); }
  }

  if (!formData) return null;
  return (
    <section className="bg-surface border border-border rounded-xl p-5 mt-4">
      <div className="flex flex-wrap items-start justify-between gap-3 mb-4"><div className="flex items-start gap-2.5"><Clock3 className="w-5 h-5 text-primary mt-0.5" /><div><h3 className="font-semibold text-foreground">Forecast risiko</h3><p className="text-xs text-muted mt-1">Simulasi pola 24 jam atau 7 hari untuk membantu perencanaan aktivitas.</p></div></div><div className="flex gap-2"><button type="button" onClick={() => loadForecast(24)} disabled={loading} className={`px-3 py-2 rounded-lg text-xs font-semibold border ${horizon === 24 ? 'border-primary text-primary' : 'border-border text-muted'}`}>24 jam</button><button type="button" onClick={() => loadForecast(168)} disabled={loading} className={`px-3 py-2 rounded-lg text-xs font-semibold border ${horizon === 168 ? 'border-primary text-primary' : 'border-border text-muted'}`}>7 hari</button></div></div>
      {!result && <button type="button" onClick={() => loadForecast(24)} disabled={loading} className="inline-flex items-center gap-2 px-3 py-2 rounded-lg bg-primary/10 text-primary text-xs font-semibold">{loading && <Loader2 className="w-3.5 h-3.5 animate-spin" />}Tampilkan forecast</button>}
      {result?.error && <p className="text-xs text-risk-high">{result.error}</p>}
      {result?.forecast && <><div className="flex items-center justify-between text-xs text-muted mb-2"><span>{result.forecast.length} titik simulasi</span><span>Puncak: {result.peak?.risk_label} ({Math.round((result.peak?.confidence || 0) * 100)}%)</span></div><div className="flex items-end gap-0.5 h-24 overflow-hidden">{result.forecast.map((point) => <div key={point.timestamp} title={`${point.risk_label} · ${Math.round(point.confidence * 100)}%`} className={`flex-1 min-w-[2px] rounded-t ${point.risk_class === 2 ? 'bg-rose-500' : point.risk_class === 1 ? 'bg-amber-500' : 'bg-emerald-500'}`} style={{ height: `${Math.max(8, point.confidence * 100)}%` }} />)}</div><p className="text-[11px] text-muted mt-3">Catatan: hasil ini simulasi pola periodik, bukan pembacaan sensor atau diagnosis.</p></>}
    </section>
  );
}
