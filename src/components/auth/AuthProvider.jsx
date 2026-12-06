'use client';

import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import {
  getCurrentUser,
  loginAccount,
  logoutAccount,
  registerAccount,
  setAccessToken,
} from '@/lib/api';

const AuthContext = createContext(null);
const TOKEN_KEY = 'respirashield-access-token';

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [ready, setReady] = useState(false);

  const clearSession = useCallback(() => {
    localStorage.removeItem(TOKEN_KEY);
    setAccessToken(null);
    setUser(null);
  }, []);

  const restoreSession = useCallback(async () => {
    const token = localStorage.getItem(TOKEN_KEY);
    if (!token) {
      setReady(true);
      return;
    }
    setAccessToken(token);
    try {
      setUser(await getCurrentUser());
    } catch {
      clearSession();
    } finally {
      setReady(true);
    }
  }, [clearSession]);

  useEffect(() => {
    const task = setTimeout(restoreSession, 0);
    return () => clearTimeout(task);
  }, [restoreSession]);

  const completeAuth = useCallback((result) => {
    localStorage.setItem(TOKEN_KEY, result.accessToken);
    setAccessToken(result.accessToken);
    setUser(result.user);
  }, []);

  const login = useCallback(async (credentials) => {
    const result = await loginAccount(credentials);
    completeAuth(result);
    return result.user;
  }, [completeAuth]);

  const register = useCallback(async (details) => {
    const result = await registerAccount(details);
    completeAuth(result);
    return result.user;
  }, [completeAuth]);

  const logout = useCallback(async () => {
    try {
      await logoutAccount();
    } finally {
      clearSession();
    }
  }, [clearSession]);

  return (
    <AuthContext.Provider value={{ user, setUser, ready, login, register, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth harus digunakan di dalam AuthProvider.');
  return context;
}
