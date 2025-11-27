import secureStorage from './secureStorage';

const STORAGE_KEY = 'login_attempts';
const MAX_ATTEMPTS = 5;
const WINDOW_MS = 15 * 60 * 1000; // 15 minutes
const LOCKOUT_MS = 5 * 60 * 1000; // 5 minutes

interface AttemptState {
  [email: string]: {
    attempts: number[];
    lockedUntil?: number;
  };
}

const now = () => Date.now();
const normalise = (value: string) => value.trim().toLowerCase();

class LoginRateLimiter {
  private read(): AttemptState {
    return secureStorage.get<AttemptState>(STORAGE_KEY) ?? {};
  }

  private persist(state: AttemptState) {
    secureStorage.set(STORAGE_KEY, state);
  }

  ensureCanAttempt(email: string) {
    const formattedEmail = normalise(email);
    const state = this.read();
    const entry = state[formattedEmail];

    if (!entry) return;

    if (entry.lockedUntil && entry.lockedUntil > now()) {
      const secondsLeft = Math.ceil((entry.lockedUntil - now()) / 1000);
      throw new Error(`Too many failed attempts. Please try again in ${secondsLeft} seconds.`);
    }
  }

  registerFailure(email: string) {
    const formattedEmail = normalise(email);
    const state = this.read();
    const entry = state[formattedEmail] ?? { attempts: [] };
    const cutoff = now() - WINDOW_MS;

    entry.attempts = [...entry.attempts, now()].filter((attempt) => attempt > cutoff);

    if (entry.attempts.length >= MAX_ATTEMPTS) {
      entry.lockedUntil = now() + LOCKOUT_MS;
      entry.attempts = [];
    }

    state[formattedEmail] = entry;
    this.persist(state);
  }

  registerSuccess(email: string) {
    const formattedEmail = normalise(email);
    const state = this.read();
    if (state[formattedEmail]) {
      delete state[formattedEmail];
      this.persist(state);
    }
  }
}

export default new LoginRateLimiter();
