import { Navigate, Outlet } from 'react-router-dom';
import { useMemo } from 'react';
import useAuth from '../hooks/useAuth';

const ProtectedRoute = () => {
  const { user, loading } = useAuth();

  const content = useMemo(() => {
    if (loading) {
      return (
        <div className="page-loader">
          <p>Checking authentication status...</p>
        </div>
      );
    }

    if (!user) {
      return <Navigate to="/login" replace />;
    }

    return <Outlet />;
  }, [loading, user]);

  return content;
};

export default ProtectedRoute;
