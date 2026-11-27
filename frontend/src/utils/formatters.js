// Date, time, and reference code formatting helpers

export const formatDate = (isoString) => {
    return new Date(isoString).toLocaleDateString('en-LK', {
        year: 'numeric', month: 'short', day: 'numeric',
    });
};

export const formatDateTime = (isoString) => {
    return new Date(isoString).toLocaleString('en-LK', {
        year: 'numeric', month: 'short', day: 'numeric',
        hour: '2-digit', minute: '2-digit',
    });
};

export const formatTimeAgo = (isoString) => {
    const seconds = Math.floor((Date.now() - new Date(isoString)) / 1000);
    if (seconds < 60) return 'just now';
    if (seconds < 3600) return `${Math.floor(seconds / 60)}m ago`;
    if (seconds < 86400) return `${Math.floor(seconds / 3600)}h ago`;
    return `${Math.floor(seconds / 86400)}d ago`;
};
