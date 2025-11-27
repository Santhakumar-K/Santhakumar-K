import { FormEvent, useMemo, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import AuthCard from '../components/layout/AuthCard';
import useAuth from '../hooks/useAuth';
import { ROLE_ROUTES } from '../constants/roles';
import { validatePassword } from '../utils/passwordValidator';

const RegisterPage = () => {
  const navigate = useNavigate();
  const { signUp } = useAuth();
  const [form, setForm] = useState({
    fullName: '',
    email: '',
    password: '',
    confirmPassword: ''
  });
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const passwordValidation = useMemo(() => validatePassword(form.password), [form.password]);

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setSubmitting(true);
    setError('');
    setSuccess('');

    if (form.password !== form.confirmPassword) {
      setError('Passwords do not match');
      setSubmitting(false);
      return;
    }

    if (!passwordValidation.valid) {
      setError(passwordValidation.errors.join('. '));
      setSubmitting(false);
      return;
    }

    const payload = {
      email: form.email.trim().toLowerCase(),
      password: form.password,
      confirmPassword: form.confirmPassword,
      fullName: form.fullName.trim()
    };

    try {
      const profile = await signUp(payload);

      setSuccess('Account created! Redirecting to your dashboard...');
      setTimeout(() => navigate(ROLE_ROUTES[profile.role]), 800);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to register.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="auth-page">
      <AuthCard title="Create account" subtitle="Register to get started">
        <form onSubmit={handleSubmit}>
          <label>
            Full name
            <input
              type="text"
              value={form.fullName}
              onChange={(event) => setForm({ ...form, fullName: event.target.value })}
              required
            />
          </label>

          <label>
            Email address
            <input
              type="email"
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
              autoComplete="new-password"
              value={form.password}
              onChange={(event) => setForm({ ...form, password: event.target.value })}
              required
            />
          </label>

          <label>
            Confirm password
            <input
              type="password"
              autoComplete="new-password"
              value={form.confirmPassword}
              onChange={(event) => setForm({ ...form, confirmPassword: event.target.value })}
              required
            />
          </label>

          {!passwordValidation.valid && form.password.length > 0 && (
            <ul className="error-text">
              {passwordValidation.errors.map((message) => (
                <li key={message}>{message}</li>
              ))}
            </ul>
          )}

          {error && <span className="error-text">{error}</span>}
          {success && <span className="success-text">{success}</span>}

          <button className="primary-button" type="submit" disabled={submitting}>
            {submitting ? 'Creating account...' : 'Register'}
          </button>
        </form>

        <div className="form-footer">
          <span>
            Already have an account? <Link to="/login">Sign in</Link>
          </span>
        </div>
      </AuthCard>
    </div>
  );
};

export default RegisterPage;
