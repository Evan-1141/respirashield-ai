'use client';

import { useEffect, useState } from 'react';
import Header from '@/components/layout/Header';
import { getModelBenchmark } from '@/lib/api';
import { FlaskConical, Loader2 } from 'lucide-react';

export default function ModelLabPage() {
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);
  useEffect(() => { getModelBenchmark().then(setData).catch((err) => setError(err.message)); }, []);
  return <div className="max-w-5xl mx-auto"><Header title="Laboratorium Model" subtitle="Bandingkan beberapa algoritma secara transparan dengan benchmark sintetis." />
    <div className="bg-amber-500/10 border border-amber-500/30 text-amber-700 dark:text-amber-300 rounded-xl p-4 mb-4 text-sm">Benchmark ini memakai data sintetis dan bukan bukti akurasi klinis. Gunakan untuk memahami trade-off model.</div>
    {error && <div className="text-sm text-risk-high mb-4">{error}</div>}
    {!data && !error && <Loader2 className="w-5 h-5 animate-spin text-primary" />}
    {data && <div className="bg-surface border border-border rounded-xl p-5"><div className="flex items-center gap-2 mb-4"><FlaskConical className="w-5 h-5 text-primary" /><h2 className="font-semibold">Cross-validation 5-fold · {data.dataset.samples} sampel sintetis</h2></div><div className="overflow-x-auto"><table className="w-full text-sm"><thead><tr className="text-left text-xs text-muted border-b border-border"><th className="py-2">Model</th><th className="py-2">Accuracy</th><th className="py-2">F1 macro</th><th className="py-2">Precision macro</th></tr></thead><tbody>{data.models.map((item, index) => <tr key={item.model} className="border-b border-border last:border-0"><td className="py-3 font-medium">{index === 0 ? '★ ' : ''}{item.model}</td><td className="py-3">{(item.accuracy * 100).toFixed(1)}%</td><td className="py-3">{(item.f1_macro * 100).toFixed(1)}%</td><td className="py-3">{(item.precision_macro * 100).toFixed(1)}%</td></tr>)}</tbody></table></div></div>}
  </div>;
}
