import './EmptyState.css';

/**
 * A reusable empty state component.
 * @param {string} title - Main message
 * @param {string} subtitle - Secondary message
 * @param {ReactNode} icon - Optional icon to display
 */
const EmptyState = ({ title, subtitle, icon }) => {
  return (
    <div className="empty-state">
      {icon && <div className="empty-state-icon">{icon}</div>}
      <h3 className="empty-state-title">{title}</h3>
      {subtitle && <p className="empty-state-subtitle">{subtitle}</p>}
    </div>
  );
};

export default EmptyState;