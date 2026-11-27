import { useState } from 'react';
import { useAuth } from '../../hooks/useAuth';
import { useNavigate, useLocation } from 'react-router-dom';
import './LoginPage.css';

/**
 * Modern Login Page with development bypass.
 */
function LoginPage() {
  const [email, setEmail] = useState('test@example.com');
  const [password, setPassword] = useState('password123');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [error, setError] = useState('');

  const { login } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();

  const from = location.state?.from?.pathname || '/notifications';

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setIsSubmitting(true);

    try {
      await login(email, password);
      navigate(from, { replace: true });
    } catch (err) {
      setError('Invalid credentials. Please try again.');
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="login-page">
      <div className="login-glass-card">
        <header className="login-header">
          <div className="logo-container">
            <span className="logo-icon">🔍</span>
            <h1 className="logo-text">CampusFind</h1>
          </div>
          <h2>Welcome Back</h2>
          <p>Enter your details to access your dashboard</p>
        </header>

        <form className="login-form" onSubmit={handleSubmit}>
          {error && <div className="login-error-alert">{error}</div>}

          <div className="form-group">
            <label htmlFor="email">Campus Email</label>
            <input
              id="email"
              type="email"
              placeholder="e.g. name@campus.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="password">Password</label>
            <input
              id="password"
              type="password"
              placeholder="••••••••"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </div>

          <div className="login-options">
            <label className="remember-me">
              <input type="checkbox" />
              <span>Remember me</span>
            </label>
            <button type="button" className="forgot-password">Forgot password?</button>
          </div>

          <button
            type="submit"
            className="login-submit-btn"
            disabled={isSubmitting}
          >
            {isSubmitting ? 'Signing in...' : 'Sign In'}
          </button>
        </form>

        <footer className="login-footer">
          <p>Don't have an account? <button className="register-link">Register</button></p>
          <div className="dev-notice">
            <p><strong>Dev Note:</strong> Any credentials will work for testing purposes.</p>
          </div>
        </footer>
      </div>

      <div className="login-background-decor">
        <div className="circle circle-1"></div>
        <div className="circle circle-2"></div>
      </div>
    </div>
  );
}

export default LoginPage;