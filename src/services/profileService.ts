import type { UserProfile, UserRole } from '../types/auth';
import { supabase } from '../supabaseClient';

const DEFAULT_ROLE: UserRole = 'student';

const ROLE_PERMISSIONS: Record<UserRole, string[]> = {
  admin: ['users.manage', 'reports.view', 'settings.update'],
  staff: ['students.view', 'tickets.manage'],
  student: ['courses.view', 'tickets.create'],
  technician: ['tickets.resolve', 'inventory.view']
};

const mapProfile = (payload: any): UserProfile => {
  const role = (payload.role ?? DEFAULT_ROLE) as UserRole;
  const permissions = Array.isArray(payload.permissions) && payload.permissions.length > 0
    ? payload.permissions
    : ROLE_PERMISSIONS[role];

  return {
    id: payload.id,
    userId: payload.user_id,
    email: payload.email,
    fullName: payload.full_name,
    role,
    permissions,
    createdAt: payload.created_at,
    updatedAt: payload.updated_at
  };
};

const profileService = {
  async getProfileByUserId(
    userId: string,
    defaults?: { email?: string; fullName?: string; role?: UserRole; permissions?: string[] }
  ): Promise<UserProfile> {
    const { data, error } = await supabase
      .from('user_profiles')
      .select('id,user_id,email,full_name,role,permissions,created_at,updated_at')
      .eq('user_id', userId)
      .maybeSingle();

    if (error) {
      console.error('Failed to get user profile', error);
      throw new Error('Unable to fetch user profile.');
    }

    if (!data) {
      return this.createProfile({
        userId,
        email: defaults?.email ?? '',
        fullName: defaults?.fullName ?? 'User',
        role: defaults?.role ?? DEFAULT_ROLE,
        permissions: defaults?.permissions
      });
    }

    return mapProfile(data);
  },

  async createProfile(profile: {
    userId: string;
    email: string;
    fullName: string;
    role?: UserRole;
    permissions?: string[];
  }): Promise<UserProfile> {
    const payload = {
      user_id: profile.userId,
      email: profile.email,
      full_name: profile.fullName,
      role: profile.role ?? DEFAULT_ROLE,
      permissions: profile.permissions ?? ROLE_PERMISSIONS[profile.role ?? DEFAULT_ROLE]
    };

    const { data, error } = await supabase
      .from('user_profiles')
      .upsert(payload)
      .select('id,user_id,email,full_name,role,permissions,created_at,updated_at')
      .single();

    if (error) {
      console.error('Failed to create user profile', error);
      throw new Error('Unable to create user profile.');
    }

    return mapProfile(data);
  },

  async updateProfileRole(userId: string, role: UserRole): Promise<UserProfile> {
    const { data, error } = await supabase
      .from('user_profiles')
      .update({
        role,
        permissions: ROLE_PERMISSIONS[role]
      })
      .eq('user_id', userId)
      .select('id,user_id,email,full_name,role,permissions,created_at,updated_at')
      .single();

    if (error) {
      console.error('Failed to update user role', error);
      throw new Error('Unable to update user role.');
    }

    return mapProfile(data);
  }
};

export default profileService;
export { ROLE_PERMISSIONS };
