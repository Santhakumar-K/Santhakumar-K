import { FormEvent, useState } from 'react';
import { Link } from 'react-router-dom';
import AuthCard from '../components/layout/AuthCard';
import useAuth from '../hooks/useAuth';

const PasswordResetPage = () => {
  const { resetPassword } = useAuth();
  const [email, setEmail] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setSubmitting(true);
    setError('');
    setSuccess('');

    const normalised = email.trim().toLowerCase();

    try {
      await resetPassword(normalised);
      setSuccess('Check your inbox for a password reset link. Follow the verification email to continue.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unable to send reset email.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="auth-page">
      <AuthCard title="Reset password" subtitle="We will send you a verification link">
        <form onSubmit={handleSubmit}>
          <label>
            Email address
            <input
              type="email"
              autoComplete="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              required
            />
          </label>

          {error && <span className="error-text">{error}</span>}
          {success && <span className="success-text">{success}</span>}

          <button className="primary-button" type="submit" disabled={submitting}>
            {submitting ? 'Sending link...' : 'Send reset link'}
          </button>
        </form>

        <div className="form-footer">
          <span>
            Remembered it? <Link to="/login">Go back to login</Link>
          </span>
        </div>
      </AuthCard>
    </div>
  );
};

export default PasswordResetPage;
