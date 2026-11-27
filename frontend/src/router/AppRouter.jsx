import { Routes, Route, Navigate } from 'react-router-dom';
import ProtectedRoute from '../components/ProtectedRoute';

// Split route imports — each role has its own file to avoid merge conflicts
import authRoutes from './authRoutes';
import studentRoutes from './studentRoutes';
import securityRoutes from './securityRoutes';
import adminRoutes from './adminRoutes';
import analyticsRoutes from './analyticsRoutes';
import notificationRoutes from './notificationRoutes';

function AppRouter() {
    return (
        <Routes>
            {/* Public routes */}
            {authRoutes}
            <Route path="/" element={<Navigate to="/notifications" replace />} />

            {/* Student routes */}
            <Route element={<ProtectedRoute allowedRoles={['STUDENT']} />}>
                {studentRoutes}
            </Route>

            {/* Security routes */}
            <Route element={<ProtectedRoute allowedRoles={['SECURITY']} />}>
                {securityRoutes}
            </Route>

            {/* Admin routes */}
            <Route element={<ProtectedRoute allowedRoles={['ADMIN']} />}>
                {adminRoutes}
            </Route>

            {/* Analytics — Admin only */}
            <Route element={<ProtectedRoute allowedRoles={['ADMIN']} />}>
                {analyticsRoutes}
            </Route>

            {/* Notifications — all authenticated roles */}
            <Route element={<ProtectedRoute allowedRoles={['STUDENT', 'SECURITY', 'ADMIN']} />}>
                {notificationRoutes}
            </Route>
        </Routes>
    );
}

export default AppRouter;
