'use client';

import { useMemo, useState } from 'react';
import { GitCompare, Loader2 } from 'lucide-react';
import { compareWhatIf } from '@/lib/api';

const riskColor = { Rendah: 'text-emerald-600', Sedang: 'text-amber-600', Tinggi: 'text-rose-600' };

export default function WhatIfSimulator({ formData }) {
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const scenarios = useMemo(() => {
    if (!formData) return [];
    return [
      { name: 'PM2.5 turun 30%', changes: { PM2_5: Number(formData.pm25) * 0.7 } },
      { name: 'Paparan outdoor berkurang 50%', changes: { Durasi_Paparan_Outdoor: Number(formData.outdoorExposure) * 0.5 } },
      { name: 'Polutan utama turun', changes: { PM2_5: Number(formData.pm25) * 0.7, PM10: Number(formData.pm10) * 0.75, CO: Number(formData.co) * 0.8 } },
    ];
  }, [formData]);

  async function runSimulation() {
    setLoading(true);
    try { setResult(await compareWhatIf(formData, scenarios)); }
    catch (error) { setResult({ error: error.message }); }
    finally { setLoading(false); }
  }

  if (!formData) return null;
  return (
    <section className="bg-surface border border-border rounded-xl p-5 mt-4">
      <div className="flex items-start justify-between gap-3 mb-4">
        <div className="flex items-start gap-2.5"><GitCompare className="w-5 h-5 text-primary mt-0.5" /><div><h3 className="font-semibold text-foreground">What-if simulator</h3><p className="text-xs text-muted mt-1">Uji perubahan input tanpa menyimpan prediksi tambahan ke riwayat.</p></div></div>
        <button type="button" onClick={runSimulation} disabled={loading} className="inline-flex items-center gap-2 px-3 py-2 rounded-lg bg-primary text-primary-foreground text-xs font-semibold disabled:opacity-50">{loading && <Loader2 className="w-3.5 h-3.5 animate-spin" />}Jalankan simulasi</button>
      </div>
      {result?.error && <p className="text-xs text-risk-high">{result.error}</p>}
      {result?.scenarios?.length > 0 && <div className="grid gap-2">{result.scenarios.map((item) => <div key={item.name} className="flex flex-wrap items-center justify-between gap-2 bg-surface-secondary rounded-lg px-3 py-2 text-sm"><span className="font-medium text-foreground">{item.name}</span><span className={`${riskColor[item.risk_label] || 'text-foreground'} font-semibold`}>{item.risk_label}</span><span className="text-xs text-muted">Skor {Math.round(item.prediction_score * 100)}% · Δ {(item.delta_score * 100).toFixed(1)} poin</span></div>)}</div>}
    </section>
  );
}
