const STORAGE_PREFIX = 'phase1_secure_';
const SECRET = import.meta.env.VITE_SECURE_STORAGE_SECRET || 'phase1-auth-secret';

const memoryStore = new Map<string, string>();

const hasWindow = () => typeof window !== 'undefined' && typeof window.localStorage !== 'undefined';

const encode = (value: string) => btoa(encodeURIComponent(`${SECRET}:${value}`));

const decode = (payload: string) => {
  try {
    const decoded = decodeURIComponent(atob(payload));
    const prefix = `${SECRET}:`;
    if (!decoded.startsWith(prefix)) {
      return '';
    }
    return decoded.slice(prefix.length);
  } catch (error) {
    console.error('Failed to decode secure storage payload', error);
    return '';
  }
};

class SecureStorage {
  set<T>(key: string, value: T) {
    const serialised = JSON.stringify(value);
    const encrypted = encode(serialised);

    if (hasWindow()) {
      window.localStorage.setItem(`${STORAGE_PREFIX}${key}`, encrypted);
    } else {
      memoryStore.set(`${STORAGE_PREFIX}${key}`, encrypted);
    }
  }

  get<T>(key: string): T | null {
    const stored = hasWindow()
      ? window.localStorage.getItem(`${STORAGE_PREFIX}${key}`)
      : memoryStore.get(`${STORAGE_PREFIX}${key}`);

    if (!stored) return null;

    const decrypted = decode(stored);

    try {
      return JSON.parse(decrypted) as T;
    } catch (error) {
      console.error('Failed to parse secure storage payload', error);
      return null;
    }
  }

  remove(key: string) {
    if (hasWindow()) {
      window.localStorage.removeItem(`${STORAGE_PREFIX}${key}`);
    } else {
      memoryStore.delete(`${STORAGE_PREFIX}${key}`);
    }
  }

  clear() {
    if (hasWindow()) {
      Object.keys(window.localStorage)
        .filter((itemKey) => itemKey.startsWith(STORAGE_PREFIX))
        .forEach((itemKey) => window.localStorage.removeItem(itemKey));
    } else {
      memoryStore.clear();
    }
  }
}

export default new SecureStorage();
