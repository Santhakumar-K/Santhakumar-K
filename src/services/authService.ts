import type { Session, User } from '@supabase/supabase-js';
import { supabase } from '../supabaseClient';
import type { LoginPayload, PasswordResetPayload, SignUpPayload, UserProfile } from '../types/auth';
import profileService from './profileService';
import sessionService from './sessionService';
import { assertStrongPassword } from '../utils/passwordValidator';
import secureStorage from '../utils/secureStorage';
import rateLimiter from '../utils/loginRateLimiter';

const ROLE_STORAGE_KEY = 'user_role';

interface AuthResult {
  user: User;
  session: Session | null;
  profile: UserProfile;
}

const storeRoleData = (profile: UserProfile) => {
  secureStorage.set(ROLE_STORAGE_KEY, {
    role: profile.role,
    permissions: profile.permissions
  });
};

const handleAuthResponse = async (
  data: { user: User | null; session: Session | null },
  email?: string,
  fullName?: string
): Promise<AuthResult> => {
  if (!data.user) {
    throw new Error('Authentication failed. Please try again.');
  }

  sessionService.saveSession(data.session);

  const defaults = {
    email: email ?? data.user.email ?? '',
    fullName: fullName ?? data.user.user_metadata?.full_name ?? 'User',
    role: (data.user.user_metadata?.role as UserProfile['role']) || undefined
  };

  let profile: UserProfile;

  try {
    profile = await profileService.getProfileByUserId(data.user.id, defaults);
  } catch (error) {
    profile = await profileService.createProfile({
      userId: data.user.id,
      email: defaults.email,
      fullName: defaults.fullName,
      role: defaults.role
    });
  }

  storeRoleData(profile);

  return {
    user: data.user,
    session: data.session,
    profile
  };
};

const authService = {
  async signUp(payload: SignUpPayload): Promise<AuthResult> {
    assertStrongPassword(payload.password);

    const email = payload.email.trim().toLowerCase();
    const redirectTo = import.meta.env.VITE_SUPABASE_RESET_REDIRECT_URL;
    const { data, error } = await supabase.auth.signUp({
      email,
      password: payload.password,
      options: {
        data: {
          full_name: payload.fullName.trim(),
          role: payload.role ?? 'student'
        },
        ...(redirectTo ? { emailRedirectTo: redirectTo } : {})
      }
    });

    if (error) {
      throw new Error(error.message);
    }

    return handleAuthResponse(data, email, payload.fullName.trim());
  },

  async login(payload: LoginPayload): Promise<AuthResult> {
    const email = payload.email.trim().toLowerCase();
    rateLimiter.ensureCanAttempt(email);

    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password: payload.password
    });

    if (error || !data.user) {
      rateLimiter.registerFailure(email);
      throw new Error(error?.message ?? 'Invalid login credentials');
    }

    rateLimiter.registerSuccess(email);

    return handleAuthResponse(data, email);
  },

  async resetPassword(payload: PasswordResetPayload): Promise<void> {
    const redirectTo = payload.redirectTo ?? import.meta.env.VITE_SUPABASE_RESET_REDIRECT_URL;
    const options = redirectTo ? { redirectTo } : undefined;
    const email = payload.email.trim().toLowerCase();
    const { error } = await supabase.auth.resetPasswordForEmail(email, options);

    if (error) {
      throw new Error(error.message);
    }
  },

  async logout(): Promise<void> {
    await supabase.auth.signOut();
    sessionService.clearSession();
    secureStorage.remove(ROLE_STORAGE_KEY);
  },

  async getActiveSession(): Promise<Session | null> {
    const { data } = await supabase.auth.getSession();
    if (data.session) {
      sessionService.saveSession(data.session);
      return data.session;
    }

    return sessionService.restoreSession();
  },

  onAuthStateChange(callback: (event: string, session: Session | null) => void) {
    const { data } = supabase.auth.onAuthStateChange(async (event, session) => {
      if (session) {
        sessionService.saveSession(session);
      }
      if (event === 'TOKEN_REFRESHED') {
        await sessionService.refreshIfNeeded();
      }
      callback(event, session);
    });

    return () => {
      data.subscription.unsubscribe();
    };
  }
};

export default authService;
