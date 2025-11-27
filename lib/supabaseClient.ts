"use client";

import { createClient, type SupabaseClient } from '@supabase/supabase-js';

type BrowserClient = SupabaseClient | null;

let browserClient: BrowserClient = null;

export const getSupabaseBrowserClient = (): BrowserClient => {
  if (browserClient) {
    return browserClient;
  }

  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!supabaseUrl || !supabaseAnonKey) {
    console.warn('Supabase environment variables are missing. Realtime features are disabled.');
    return null;
  }

  browserClient = createClient(supabaseUrl, supabaseAnonKey, {
    auth: {
      persistSession: true
    },
    realtime: {
      params: {
        eventsPerSecond: 2
      }
    }
  });

  return browserClient;
};
