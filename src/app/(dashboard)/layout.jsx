'use client';

import { useEffect } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import ThemeProvider from '@/components/layout/ThemeProvider';
import Sidebar from '@/components/layout/Sidebar';
import MobileNav from '@/components/layout/MobileNav';
import LoadingSpinner from '@/components/ui/LoadingSpinner';
import { useAuth } from '@/components/auth/AuthProvider';

export default function DashboardLayout({ children }) {
  const { user, ready } = useAuth();
  const router = useRouter();
  const pathname = usePathname();

  useEffect(() => {
    if (ready && !user) router.replace(`/login?next=${encodeURIComponent(pathname)}`);
  }, [ready, user, router, pathname]);

  if (!ready || !user) return <div className="min-h-dvh flex items-center justify-center"><LoadingSpinner label="Memeriksa sesi..." /></div>;

  return (
    <ThemeProvider>
      <div className="flex h-dvh overflow-hidden">
        <Sidebar />
        <div className="flex flex-col flex-1 min-w-0 overflow-hidden">
          <MobileNav />
          <main className="flex-1 overflow-y-auto p-4 sm:p-6 lg:p-8 pb-20 lg:pb-8">
            {children}
          </main>
        </div>
      </div>
    </ThemeProvider>
  );
}
