import { UserRole } from '../types/auth';

export const USER_ROLES: UserRole[] = ['admin', 'staff', 'student', 'technician'];

export const ROLE_ROUTES: Record<UserRole, string> = {
  admin: '/dashboard/admin',
  staff: '/dashboard/staff',
  student: '/dashboard/student',
  technician: '/dashboard/technician'
};

export const ROLE_LABELS: Record<UserRole, string> = {
  admin: 'Administrator',
  staff: 'Staff',
  student: 'Student',
  technician: 'Technician'
};
