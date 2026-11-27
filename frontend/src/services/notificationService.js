import api from './axiosInstance';

/**
 * Service for handling notification-related API requests.
 */
export const notificationService = {
    /**
     * Fetches all notifications for the authenticated user.
     * @returns {Promise<Array>} List of notifications
     */
    getNotifications: async () => {
        const response = await api.get('/notifications');
        return response.data;
    },

    /**
     * Gets the count of unread notifications.
     * @returns {Promise<number>} Unread count
     */
    getUnreadCount: async () => {
        const response = await api.get('/notifications/unread-count');
        return response.data.count;
    },

    /**
     * Marks a specific notification as read.
     * @param {number|string} id - Notification ID
     * @returns {Promise<Object>} Updated notification
     */
    markAsRead: async (id) => {
        const response = await api.put(`/notifications/${id}/read`);
        return response.data;
    },

    /**
     * Marks all notifications as read.
     * @returns {Promise<void>}
     */
    markAllAsRead: async () => {
        await api.put('/notifications/read-all');
    },

    /**
     * Dismisses (deletes) a notification.
     * @param {number|string} id - Notification ID
     * @returns {Promise<void>}
     */
    dismissNotification: async (id) => {
        await api.delete(`/notifications/${id}`);
    },
};
