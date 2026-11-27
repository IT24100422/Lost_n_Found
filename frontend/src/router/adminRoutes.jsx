import { Route } from 'react-router-dom';
import AdminHome from '../pages/admin/AdminHome';
import UserManagement from '../pages/admin/UserManagement';
import AIConfigPanel from '../pages/admin/AIConfigPanel';
import AuditLogPage from '../pages/admin/AuditLogPage';

const adminRoutes = (
    <>
        <Route path="/admin" element={<AdminHome />} />
        <Route path="/admin/users" element={<UserManagement />} />
        <Route path="/admin/ai-config" element={<AIConfigPanel />} />
        <Route path="/admin/audit" element={<AuditLogPage />} />
    </>
);

export default adminRoutes;
