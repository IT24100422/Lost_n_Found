import { formatTimeAgo } from '../utils/formatters';
import { NOTIFICATION_TYPE } from '../utils/constants';
import './NotificationCard.css';

/**
 * Card component for displaying individual notifications.
 */
const NotificationCard = ({ notification, onMarkAsRead, onDismiss }) => {
  const { id, type, title, message, read, createdAt } = notification;

  const getIcon = () => {
    switch (type) {
      case NOTIFICATION_TYPE.MATCH_ALERT: return '🔔';
      case NOTIFICATION_TYPE.REMINDER: return '⏰';
      case NOTIFICATION_TYPE.CUSTODY_UPDATE: return '📦';
      case NOTIFICATION_TYPE.SYSTEM_WARNING: return '⚠️';
      default: return '📢';
    }
  };

  const getTypeClass = () => {
    return type.toLowerCase().replace('_', '-');
  };

  return (
    <div className={`notification-card ${read ? 'read' : 'unread'} ${getTypeClass()}`}>
      <div className="notification-icon">{getIcon()}</div>
      <div className="notification-content">
        <div className="notification-header">
          <h4 className="notification-title">{title}</h4>
          <span className="notification-time">{formatTimeAgo(createdAt)}</span>
        </div>
        <p className="notification-message">{message}</p>
        <div className="notification-actions">
          {!read && (
            <button
              className="btn-mark-read"
              onClick={(e) => { e.stopPropagation(); onMarkAsRead(id); }}
            >
              Mark as read
            </button>
          )}
          <button
            className="btn-dismiss"
            onClick={(e) => { e.stopPropagation(); onDismiss(id); }}
          >
            Dismiss
          </button>
        </div>
      </div>
      {!read && <div className="unread-dot"></div>}
    </div>
  );
};

export default NotificationCard;