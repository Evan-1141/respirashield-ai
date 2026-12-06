'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { Loader2, Shield } from 'lucide-react';
import { useAuth } from '@/components/auth/AuthProvider';

export default function RegisterPage() {
  const router = useRouter();
  const { register, user, ready } = useAuth();
  const [form, setForm] = useState({ name: '', email: '', password: '', confirmation: '' });
  const [error, setError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (ready && user) router.replace('/dashboard');
  }, [ready, user, router]);

  function change(field, value) { setForm((current) => ({ ...current, [field]: value })); }

  async function handleSubmit(event) {
    event.preventDefault();
    setError('');
    if (form.password !== form.confirmation) return setError('Konfirmasi kata sandi tidak sama.');
    if (form.password.length < 8) return setError('Kata sandi minimal 8 karakter.');
    setSubmitting(true);
    try {
      await register(form);
      router.replace('/profile');
    } catch (err) {
      setError(err.message || 'Pendaftaran gagal. Coba lagi.');
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="min-h-dvh bg-background flex items-center justify-center p-4">
      <section className="w-full max-w-md bg-surface border border-border rounded-2xl p-6 sm:p-8 shadow-lg">
        <div className="flex items-center gap-3 mb-7"><div className="w-11 h-11 rounded-xl bg-primary flex items-center justify-center"><Shield className="w-6 h-6 text-primary-foreground" /></div><div><h1 className="text-xl font-semibold text-foreground">Buat akun</h1><p className="text-sm text-muted">Mulai pemantauan kesehatan Anda</p></div></div>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div><label htmlFor="name" className="block text-sm font-medium text-foreground mb-1.5">Nama</label><input id="name" type="text" autoComplete="name" required minLength="2" value={form.name} onChange={(e) => change('name', e.target.value)} className="w-full px-3 py-2.5 bg-background border border-border rounded-lg text-foreground focus:outline-none focus:ring-2 focus:ring-primary/30" /></div>
          <div><label htmlFor="email" className="block text-sm font-medium text-foreground mb-1.5">Email</label><input id="email" type="email" autoComplete="email" required value={form.email} onChange={(e) => change('email', e.target.value)} className="w-full px-3 py-2.5 bg-background border border-border rounded-lg text-foreground focus:outline-none focus:ring-2 focus:ring-primary/30" /></div>
          <div><label htmlFor="password" className="block text-sm font-medium text-foreground mb-1.5">Kata sandi</label><input id="password" type="password" autoComplete="new-password" required minLength="8" value={form.password} onChange={(e) => change('password', e.target.value)} className="w-full px-3 py-2.5 bg-background border border-border rounded-lg text-foreground focus:outline-none focus:ring-2 focus:ring-primary/30" /></div>
          <div><label htmlFor="confirmation" className="block text-sm font-medium text-foreground mb-1.5">Konfirmasi kata sandi</label><input id="confirmation" type="password" autoComplete="new-password" required value={form.confirmation} onChange={(e) => change('confirmation', e.target.value)} className="w-full px-3 py-2.5 bg-background border border-border rounded-lg text-foreground focus:outline-none focus:ring-2 focus:ring-primary/30" /></div>
          {error && <p role="alert" className="text-sm text-risk-high">{error}</p>}
          <button disabled={submitting} className="w-full inline-flex justify-center items-center gap-2 px-4 py-2.5 bg-primary text-primary-foreground font-medium rounded-xl hover:bg-primary-hover disabled:opacity-60">{submitting && <Loader2 className="w-4 h-4 animate-spin" />}{submitting ? 'Mendaftarkan...' : 'Daftar'}</button>
        </form>
        <p className="mt-6 text-center text-sm text-muted">Sudah punya akun? <Link href="/login" className="font-medium text-primary hover:underline">Masuk</Link></p>
      </section>
    </main>
  );
}
