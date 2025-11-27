import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import type { ReactNode } from 'react';
import type { User } from '@supabase/supabase-js';
import authService from '../services/authService';
import profileService from '../services/profileService';
import sessionService from '../services/sessionService';
import type { LoginPayload, SignUpPayload, UserProfile } from '../types/auth';

interface AuthContextValue {
  user: User | null;
  profile: UserProfile | null;
  loading: boolean;
  login: (payload: LoginPayload) => Promise<UserProfile>;
  signUp: (payload: SignUpPayload) => Promise<UserProfile>;
  resetPassword: (email: string) => Promise<void>;
  logout: () => Promise<void>;
  refreshProfile: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export const AuthProvider = ({ children }: { children: ReactNode }) => {
  const [user, setUser] = useState<User | null>(null);
  const [profile, setProfile] = useState<UserProfile | null>(null);
  const [loading, setLoading] = useState(true);

  const refreshProfile = useCallback(async () => {
    if (!user) return;
    const latestProfile = await profileService.getProfileByUserId(user.id);
    setProfile(latestProfile);
  }, [user]);

  const initialise = useCallback(async () => {
    setLoading(true);
    try {
      const session = await authService.getActiveSession();
      if (session?.user) {
        setUser(session.user);
        const latestProfile = await profileService.getProfileByUserId(session.user.id);
        setProfile(latestProfile);
      } else {
        setUser(null);
        setProfile(null);
      }
    } catch (error) {
      console.error('Failed to initialise session', error);
      setUser(null);
      setProfile(null);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    initialise();
    const unsubscribe = authService.onAuthStateChange(async (_, session) => {
      if (session?.user) {
        setUser(session.user);
        const latestProfile = await profileService.getProfileByUserId(session.user.id);
        setProfile(latestProfile);
      } else {
        setUser(null);
        setProfile(null);
      }
    });

    return () => unsubscribe();
  }, [initialise]);

  useEffect(() => {
    const interval = setInterval(() => {
      sessionService.refreshIfNeeded().catch((error) => {
        console.error('Token refresh failed', error);
      });
    }, 60_000);

    return () => clearInterval(interval);
  }, []);

  const login = useCallback(async (payload: LoginPayload) => {
    const result = await authService.login(payload);
    setUser(result.user);
    setProfile(result.profile);
    return result.profile;
  }, []);

  const signUp = useCallback(async (payload: SignUpPayload) => {
    const result = await authService.signUp(payload);
    setUser(result.user);
    setProfile(result.profile);
    return result.profile;
  }, []);

  const resetPassword = useCallback(async (email: string) => {
    await authService.resetPassword({ email });
  }, []);

  const logout = useCallback(async () => {
    await authService.logout();
    setUser(null);
    setProfile(null);
  }, []);

  const value = useMemo(
    () => ({
      user,
      profile,
      loading,
      login,
      signUp,
      resetPassword,
      logout,
      refreshProfile
    }),
    [user, profile, loading, login, signUp, resetPassword, logout, refreshProfile]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export const useAuthContext = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuthContext must be used within an AuthProvider');
  }

  return context;
};
