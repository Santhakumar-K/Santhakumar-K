import { Link } from 'react-router-dom';

const NotFoundPage = () => {
  return (
    <main style={{ padding: '5rem 1rem', textAlign: 'center' }}>
      <h1>404 - Page not found</h1>
      <p>The page you are looking for doesn't exist.</p>
      <Link to="/login">Return to login</Link>
    </main>
  );
};

export default NotFoundPage;
