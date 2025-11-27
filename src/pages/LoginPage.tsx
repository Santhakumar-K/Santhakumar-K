import { FormEvent, useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import AuthCard from '../components/layout/AuthCard';
import useAuth from '../hooks/useAuth';
import { ROLE_ROUTES } from '../constants/roles';
import secureStorage from '../utils/secureStorage';

const REMEMBER_KEY = 'remembered_email';

const LoginPage = () => {
  const navigate = useNavigate();
  const { login } = useAuth();
  const [form, setForm] = useState({
    email: '',
    password: '',
    rememberMe: true
  });
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  useEffect(() => {
    const storedEmail = secureStorage.get<string>(REMEMBER_KEY);
    if (storedEmail) {
      setForm((current) => ({ ...current, email: storedEmail }));
    }
  }, []);

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setSubmitting(true);
    setError('');
    setSuccess('');

    const normalisedEmail = form.email.trim().toLowerCase();

    try {
      const profile = await login({
        email: normalisedEmail,
        password: form.password,
        rememberMe: form.rememberMe
      });

      if (form.rememberMe) {
        secureStorage.set(REMEMBER_KEY, normalisedEmail);
      } else {
        secureStorage.remove(REMEMBER_KEY);
      }

      setSuccess('Login successful! Redirecting to your dashboard...');
      setTimeout(() => navigate(ROLE_ROUTES[profile.role]), 600);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to login.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="auth-page">
      <AuthCard title="Welcome back" subtitle="Sign in to continue">
        <form onSubmit={handleSubmit}>
          <label>
            Email address
            <input
              type="email"
              name="email"
              autoComplete="email"
              value={form.email}
              onChange={(event) => setForm({ ...form, email: event.target.value })}
              required
            />
          </label>

          <label>
            Password
            <input
              type="password"
              name="password"
              autoComplete="current-password"
              value={form.password}
              onChange={(event) => setForm({ ...form, password: event.target.value })}
              required
            />
          </label>

          <div className="auth-card__actions">
            <label className="inline">
              <input
                type="checkbox"
                checked={form.rememberMe}
                onChange={(event) => setForm({ ...form, rememberMe: event.target.checked })}
              />
              Remember me
            </label>
            <Link to="/password-reset">Forgot password?</Link>
          </div>

          {error && <span className="error-text">{error}</span>}
          {success && <span className="success-text">{success}</span>}

          <button className="primary-button" type="submit" disabled={submitting}>
            {submitting ? 'Signing in...' : 'Sign in'}
          </button>
        </form>
        <div className="form-footer">
          <span>
            Need an account? <Link to="/register">Register now</Link>
          </span>
        </div>
      </AuthCard>
    </div>
  );
};

export default LoginPage;
