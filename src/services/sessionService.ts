import type { Session } from '@supabase/supabase-js';
import { supabase } from '../supabaseClient';
import secureStorage from '../utils/secureStorage';
import type { SessionTokens } from '../types/auth';

const SESSION_KEY = 'auth_session';

const sessionService = {
  saveSession(session: Session | null) {
    if (!session || !session.refresh_token) {
      secureStorage.remove(SESSION_KEY);
      return;
    }

    const tokens: SessionTokens = {
      access_token: session.access_token,
      refresh_token: session.refresh_token,
      expires_at: session.expires_at ?? Math.round(Date.now() / 1000) + 3600
    };

    secureStorage.set(SESSION_KEY, tokens);
  },

  loadTokens(): SessionTokens | null {
    return secureStorage.get<SessionTokens>(SESSION_KEY);
  },

  clearSession() {
    secureStorage.remove(SESSION_KEY);
  },

  async restoreSession(): Promise<Session | null> {
    const tokens = this.loadTokens();
    if (!tokens) {
      return null;
    }

    const { data, error } = await supabase.auth.setSession({
      access_token: tokens.access_token,
      refresh_token: tokens.refresh_token
    });

    if (error) {
      console.error('Failed to restore session', error);
      this.clearSession();
      return null;
    }

    if (data.session) {
      this.saveSession(data.session);
      return data.session;
    }

    return null;
  },

  async refreshIfNeeded(): Promise<Session | null> {
    const tokens = this.loadTokens();
    if (!tokens) return null;

    const expiryMs = tokens.expires_at * 1000;
    const isExpiring = expiryMs - Date.now() < 60_000;

    if (!isExpiring) {
      return null;
    }

    const { data, error } = await supabase.auth.refreshSession({
      refresh_token: tokens.refresh_token
    });

    if (error) {
      console.error('Token refresh failed', error);
      this.clearSession();
      return null;
    }

    if (data.session) {
      this.saveSession(data.session);
      return data.session;
    }

    return null;
  }
};

export default sessionService;
