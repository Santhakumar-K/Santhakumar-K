import { useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import useAuth from '../hooks/useAuth';
import { ROLE_ROUTES, ROLE_LABELS } from '../constants/roles';
import type { UserRole } from '../types/auth';

const DASHBOARD_COPY: Record<UserRole, { title: string; description: string; tips: string[] }> = {
  admin: {
    title: 'Admin Control Center',
    description: 'Manage users, security policies, and global platform settings.',
    tips: ['Review pending access requests', 'Audit recent authentication events', 'Update platform announcements']
  },
  staff: {
    title: 'Staff Workspace',
    description: 'Monitor student activity and respond to internal tasks.',
    tips: ['Check today’s schedules', 'Respond to outstanding tickets', 'Share resources with students']
  },
  student: {
    title: 'Student Hub',
    description: 'Track your progress and access personalised learning paths.',
    tips: ['Review upcoming deadlines', 'Submit new support requests', 'Complete pending assignments']
  },
  technician: {
    title: 'Technician Desk',
    description: 'Resolve incidents, handle maintenance jobs, and manage inventory.',
    tips: ['Check the urgent repair queue', 'Update ticket statuses', 'Verify spare parts availability']
  }
};

const DashboardPage = () => {
  const navigate = useNavigate();
  const params = useParams();
  const viewRole = params.role as UserRole;
  const { profile, user, logout } = useAuth();

  const handleLogout = async () => {
    try {
      await logout();
      navigate('/login');
    } catch (error) {
      console.error('Logout failed', error);
    }
  };

  useEffect(() => {
    if (profile && viewRole && profile.role !== viewRole) {
      navigate(ROLE_ROUTES[profile.role], { replace: true });
    }
  }, [navigate, profile, viewRole]);

  if (!profile) {
    return (
      <main className="auth-card">
        <p>Loading your dashboard...</p>
      </main>
    );
  }

  const content = DASHBOARD_COPY[profile.role];

  return (
    <main style={{ padding: '32px' }}>
      <section className="auth-card" style={{ maxWidth: '640px' }}>
        <div className="auth-card__header" style={{ textAlign: 'left' }}>
          <p style={{ margin: 0, textTransform: 'uppercase', color: '#6366f1', fontWeight: 700 }}>
            {ROLE_LABELS[profile.role]}
          </p>
          <h1 style={{ marginTop: 8 }}>{content.title}</h1>
          <p style={{ marginTop: 4, color: '#475569' }}>{content.description}</p>
        </div>

        <div className="auth-card__body" style={{ gap: '12px' }}>
          <div>
            <strong>Signed in as:</strong>
            <p style={{ margin: '4px 0 0' }}>{user?.email}</p>
          </div>

          <div>
            <strong>Permissions</strong>
            <ul>
              {profile.permissions.map((permission) => (
                <li key={permission}>{permission}</li>
              ))}
            </ul>
          </div>

          <div>
            <strong>Next best actions</strong>
            <ul>
              {content.tips.map((tip) => (
                <li key={tip}>{tip}</li>
              ))}
            </ul>
          </div>

          <button className="primary-button" onClick={handleLogout} style={{ width: '100%' }}>
            Logout
          </button>
        </div>
      </section>
    </main>
  );
};

export default DashboardPage;
