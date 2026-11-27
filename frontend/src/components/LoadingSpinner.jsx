import './LoadingSpinner.css';

/**
 * A reusable loading spinner component.
 * @param {string} size - Optional size modifier ('sm', 'md', 'lg')
 */
const LoadingSpinner = ({ size = 'md' }) => {
  return (
    <div className={`spinner-container ${size}`}>
      <div className="spinner"></div>
    </div>
  );
};

export default LoadingSpinner;