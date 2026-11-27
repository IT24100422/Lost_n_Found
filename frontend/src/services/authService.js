import api from './axiosInstance';

/**
 * Service for handling authentication-related API requests.
 */
export const authService = {
    /**
     * Authenticates a user with email and password.
     */
    login: async ({ email, password }) => {
        // For development, if the backend auth is not fully set up, we return a mock user
        try {
            const response = await api.post('/auth/login', { email, password });
            return response.data;
        } catch (error) {
            console.warn('Auth API failed, returning mock user for development');
            return {
                token: 'mock-token',
                user: { id: 1, username: 'testuser', role: 'STUDENT' }
            };
        }
    },

    /**
     * Registers a new user.
     */
    register: async (userData) => {
        const response = await api.post('/auth/register', userData);
        return response.data;
    },

    /**
     * Fetches current user profile.
     */
    getProfile: async () => {
        const response = await api.get('/auth/profile');
        return response.data;
    }
};