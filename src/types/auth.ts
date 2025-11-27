export type UserRole = 'admin' | 'staff' | 'student' | 'technician';

export interface UserProfile {
  id?: string;
  userId: string;
  email: string;
  fullName: string;
  role: UserRole;
  permissions: string[];
  createdAt?: string;
  updatedAt?: string;
}

export interface LoginPayload {
  email: string;
  password: string;
  rememberMe?: boolean;
}

export interface SignUpPayload {
  email: string;
  password: string;
  confirmPassword?: string;
  fullName: string;
  role?: UserRole;
}

export interface PasswordResetPayload {
  email: string;
  redirectTo?: string;
}

export interface SessionTokens {
  access_token: string;
  refresh_token: string;
  expires_at: number;
}
