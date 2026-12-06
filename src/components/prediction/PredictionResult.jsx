'use client';

import RiskBadge from './RiskBadge';
import { RISK_LEVELS, AQ_THRESHOLDS, ENV_THRESHOLDS } from '@/lib/config';
import { SMOKING_LABELS } from '@/lib/mock-data';
import { RotateCcw, Clock, Info, BarChart2, Lightbulb, ShieldCheck } from 'lucide-react';

export default function PredictionResult({ result, onReset }) {
  if (!result) return null;

  const riskInfo = RISK_LEVELS[result.riskLevel];
  const { userInput, airQuality, probabilities } = result;

  return (
    <div className="space-y-4 mt-6">
      {/* Main Result */}
      <div className="bg-surface border border-border rounded-xl p-5 sm:p-6">
        <div className="flex flex-col items-center text-center mb-5">
          <p className="text-xs text-muted mb-3 uppercase tracking-wider font-semibold">Hasil Klasifikasi Risiko AI</p>
          <RiskBadge riskLevel={result.riskLevel} size="lg" />
          <p className="text-sm text-muted mt-3 max-w-md">{riskInfo?.description}</p>
        </div>

        {/* Real Class Probabilities from LogisticRegression */}
        {probabilities && (
          <div className="bg-surface-secondary/70 border border-border rounded-xl p-4 mb-5">
            <div className="flex items-center gap-2 mb-3">
              <BarChart2 className="w-4 h-4 text-primary" />
              <h4 className="text-xs font-semibold text-foreground uppercase tracking-wide">
                Distribusi Probabilitas Model (Logistic Regression)
              </h4>
            </div>

            <div className="space-y-2">
              <div>
                <div className="flex justify-between text-xs mb-1 font-medium">
                  <span className="text-risk-low">Risiko Rendah</span>
                  <span className="text-foreground">{(probabilities.low * 100).toFixed(1)}%</span>
                </div>
                <div className="w-full bg-border rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-emerald-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${probabilities.low * 100}%` }}
                  />
                </div>
              </div>

              <div>
                <div className="flex justify-between text-xs mb-1 font-medium">
                  <span className="text-risk-medium">Risiko Sedang</span>
                  <span className="text-foreground">{(probabilities.medium * 100).toFixed(1)}%</span>
                </div>
                <div className="w-full bg-border rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-amber-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${probabilities.medium * 100}%` }}
                  />
                </div>
              </div>

              <div>
                <div className="flex justify-between text-xs mb-1 font-medium">
                  <span className="text-risk-high">Risiko Tinggi</span>
                  <span className="text-foreground">{(probabilities.high * 100).toFixed(1)}%</span>
                </div>
                <div className="w-full bg-border rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-rose-500 h-2 rounded-full transition-all duration-500"
                    style={{ width: `${probabilities.high * 100}%` }}
                  />
                </div>
              </div>
            </div>
          </div>
        )}

        <div className="flex items-center gap-2 text-xs text-muted-foreground mb-4">
          <Clock className="w-3.5 h-3.5" />
          <span>
            {new Date(result.createdAt).toLocaleString('id-ID', {
              day: 'numeric', month: 'long', year: 'numeric',
              hour: '2-digit', minute: '2-digit',
            })}
          </span>
          <span className="text-muted">• ID: {result.id}</span>
        </div>

        {(result.confidence !== undefined || result.dataQuality) && (
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 mb-5">
            <div className="bg-primary/5 border border-primary/20 rounded-lg p-3"><div className="flex items-center gap-2 text-xs font-semibold text-foreground"><ShieldCheck className="w-4 h-4 text-primary" />Confidence model</div><p className="text-xl font-bold text-primary mt-1">{Math.round((result.confidence || 0) * 100)}%</p><p className="text-[11px] text-muted">Probabilitas kelas terpilih, bukan kepastian klinis.</p></div>
            <div className="bg-surface-secondary border border-border rounded-lg p-3"><p className="text-xs font-semibold text-foreground">Kualitas data</p><p className="text-sm font-semibold mt-1">{result.dataQuality?.sourceLabel || 'Input'} · {result.dataQuality?.score ?? 0}/100</p><p className="text-[11px] text-muted">Kelengkapan {result.dataQuality?.completeness ?? 100}%</p></div>
          </div>
        )}

        {result.explanation?.topFactors?.length > 0 && (
          <div className="bg-surface-secondary/70 border border-border rounded-xl p-4 mb-5"><div className="flex items-center gap-2 mb-3"><Lightbulb className="w-4 h-4 text-primary" /><h4 className="text-xs font-semibold uppercase tracking-wide">Mengapa model memilih hasil ini?</h4></div><div className="space-y-2">{result.explanation.topFactors.map((factor) => <div key={factor.feature} className="flex justify-between gap-3 text-xs"><span className="text-foreground">{factor.label} <span className="text-muted">({factor.value})</span></span><span className={factor.direction === 'menaikkan' ? 'text-risk-high' : 'text-risk-low'}>{factor.direction} · {factor.impact}</span></div>)}</div><p className="text-[11px] text-muted mt-3">{result.explanation.note}</p></div>
        )}

        {result.recommendations?.length > 0 && <div className="bg-surface-secondary/70 border border-border rounded-xl p-4 mb-5"><h4 className="text-xs font-semibold uppercase tracking-wide mb-3">Rekomendasi personal</h4><div className="grid gap-2">{result.recommendations.map((item) => <div key={item.title} className="rounded-lg bg-surface border border-border p-3"><p className="text-sm font-semibold text-foreground">{item.title}</p><p className="text-xs text-muted mt-1">{item.text}</p></div>)}</div></div>}

        {/* Summary grid */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 pt-4 border-t border-border">
          {/* User data summary */}
          <div>
            <h4 className="text-xs font-medium text-muted uppercase tracking-wide mb-2">Data Pengguna</h4>
            <div className="space-y-1.5 text-sm">
              <div className="flex justify-between">
                <span className="text-muted">Usia</span>
                <span className="text-foreground font-medium">{userInput.age} tahun</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">Riwayat Asma</span>
                <span className="text-foreground font-medium">{userInput.asthmaHistory ? 'Ya' : 'Tidak'}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">Status Merokok</span>
                <span className="text-foreground font-medium">{SMOKING_LABELS[userInput.smokingStatus] || userInput.smokingStatus}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">Paparan Outdoor</span>
                <span className="text-foreground font-medium">{userInput.outdoorExposure} jam/hari</span>
              </div>
            </div>
          </div>

          {/* Air quality summary */}
          <div>
            <h4 className="text-xs font-medium text-muted uppercase tracking-wide mb-2">Kualitas Udara</h4>
            <div className="space-y-1.5 text-sm">
              <div className="flex justify-between">
                <span className="text-muted">PM2.5</span>
                <span className="text-foreground font-medium">{airQuality.pm25} {AQ_THRESHOLDS.pm25.unit}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">PM10</span>
                <span className="text-foreground font-medium">{airQuality.pm10} {AQ_THRESHOLDS.pm10.unit}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">SO2 / NO2</span>
                <span className="text-foreground font-medium">{airQuality.so2} / {airQuality.no2} µg/m³</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">CO / O3</span>
                <span className="text-foreground font-medium">{airQuality.co} mg/m³ / {airQuality.o3} µg/m³</span>
              </div>
              <div className="flex justify-between">
                <span className="text-muted">Suhu / Kelembaban</span>
                <span className="text-foreground font-medium">{airQuality.temperature}°C / {airQuality.humidity}%</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Disclaimer */}
      <div className="flex items-start gap-2.5 bg-surface-secondary border border-border rounded-xl p-4">
        <Info className="w-4 h-4 text-primary mt-0.5 flex-shrink-0" />
        <p className="text-xs text-muted leading-relaxed">
          {result.disclaimer || 'Hasil ini merupakan klasifikasi risiko berbasis data kualitas udara dan karakteristik individu, BUKAN diagnosis medis pengganti tenaga kesehatan profesional.'}
        </p>
      </div>

      {/* Reset */}
      <button
        onClick={onReset}
        className="inline-flex items-center gap-2 px-4 py-2.5 text-sm font-medium text-muted bg-surface border border-border rounded-xl hover:text-foreground hover:border-border-hover transition-colors"
      >
        <RotateCcw className="w-4 h-4" />
        Prediksi Ulang
      </button>
    </div>
  );
}
