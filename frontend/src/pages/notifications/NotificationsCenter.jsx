import { useState, useMemo } from 'react';
import { useNotifications } from '../../hooks/useNotifications';
import { NOTIFICATION_TYPE, NOTIFICATION_TYPE_LABELS } from '../../utils/constants';
import Navbar from '../../components/Navbar';
import NotificationCard from '../../components/NotificationCard';
import MatchNotificationBanner from '../../components/MatchNotificationBanner';
import LoadingSpinner from '../../components/LoadingSpinner';
import EmptyState from '../../components/EmptyState';
import './NotificationsCenter.css';

/**
 * Main Notifications Center page.
 */
const NotificationsCenter = () => {
  const {
    notifications,
    loading,
    markAsRead,
    markAllAsRead,
    dismissNotification
  } = useNotifications();

  const [activeFilter, setActiveFilter] = useState('ALL');

  const filteredNotifications = useMemo(() => {
    if (activeFilter === 'ALL') return notifications;
    return notifications.filter(n => n.type === activeFilter);
  }, [notifications, activeFilter]);

  const matchAlerts = useMemo(() => {
    return notifications.filter(n => n.type === NOTIFICATION_TYPE.MATCH_ALERT && !n.read);
  }, [notifications]);

  const filters = [
    { id: 'ALL', label: 'All' },
    { id: NOTIFICATION_TYPE.MATCH_ALERT, label: 'Match Alerts' },
    { id: NOTIFICATION_TYPE.REMINDER, label: 'Reminders' },
    { id: NOTIFICATION_TYPE.CUSTODY_UPDATE, label: 'Custody' },
    { id: NOTIFICATION_TYPE.SYSTEM_WARNING, label: 'System' },
  ];

  return (
    <div className="notifications-page">
      <Navbar />

      <main className="notifications-container">
        <header className="notifications-header">
          <div>
            <h1 className="page-title">Notification Center</h1>
            <p className="page-subtitle">Stay updated on your item recovery process</p>
          </div>
          <button
            className="btn-text-action"
            onClick={markAllAsRead}
            disabled={!notifications.some(n => !n.read)}
          >
            Mark all as read
          </button>
        </header>

        {/* Prominent Match Alert Banners */}
        <section className="match-banners-section">
          {matchAlerts.map(match => (
            <MatchNotificationBanner
              key={match.id}
              notification={match}
              onDismiss={dismissNotification}
            />
          ))}
        </section>

        {/* Filter Tabs */}
        <nav className="filter-tabs">
          {filters.map(filter => (
            <button
              key={filter.id}
              className={`filter-tab ${activeFilter === filter.id ? 'active' : ''}`}
              onClick={() => setActiveFilter(filter.id)}
            >
              {filter.label}
              {filter.id === 'ALL' && notifications.some(n => !n.read) && (
                <span className="tab-badge"></span>
              )}
            </button>
          ))}
        </nav>

        {/* Notification List */}
        <section className="notifications-list">
          {loading && <LoadingSpinner />}

          {!loading && filteredNotifications.length === 0 && (
            <EmptyState
              title="No notifications found"
              subtitle={activeFilter === 'ALL'
                ? "You're all caught up! Check back later."
                : `No ${NOTIFICATION_TYPE_LABELS[activeFilter]} at the moment.`}
              icon="🔔"
            />
          )}

          {!loading && filteredNotifications.map(notification => (
            <NotificationCard
              key={notification.id}
              notification={notification}
              onMarkAsRead={markAsRead}
              onDismiss={dismissNotification}
            />
          ))}
        </section>
      </main>
    </div>
  );
};

export default NotificationsCenter;