import type { ReactNode } from 'react';
import './AuthCard.css';

interface AuthCardProps {
  title: string;
  subtitle?: string;
  children: ReactNode;
}

const AuthCard = ({ title, subtitle, children }: AuthCardProps) => {
  return (
    <div className="auth-card">
      <div className="auth-card__header">
        <h1>{title}</h1>
        {subtitle && <p>{subtitle}</p>}
      </div>
      <div className="auth-card__body">{children}</div>
    </div>
  );
};

export default AuthCard;
