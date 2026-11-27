import { useNavigate } from 'react-router-dom';
import './MatchNotificationBanner.css';

/**
 * A prominent banner for high-confidence match alerts.
 */
const MatchNotificationBanner = ({ notification, onDismiss }) => {
  const navigate = useNavigate();
  const { id, title, message, matchId } = notification;

  const handleViewMatch = () => {
    if (matchId) {
      navigate(`/matches/${matchId}`);
    } else {
      navigate('/notifications');
    }
  };

  return (
    <div className="match-banner">
      <div className="match-banner-accent"></div>
      <div className="match-banner-content">
        <div className="match-banner-info">
          <span className="match-banner-tag">HIGH CONFIDENCE MATCH</span>
          <h4 className="match-banner-title">{title}</h4>
          <p className="match-banner-message">{message}</p>
        </div>
        <div className="match-banner-actions">
          <button className="btn-view-match" onClick={handleViewMatch}>
            View Details
          </button>
          <button className="btn-banner-close" onClick={() => onDismiss(id)}>
            ✕
          </button>
        </div>
      </div>
    </div>
  );
};

export default MatchNotificationBanner;