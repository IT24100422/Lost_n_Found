import { Route } from 'react-router-dom';
import NotificationsCenter from '../pages/notifications/NotificationsCenter';

const notificationRoutes = (
    <>
        <Route path="/notifications" element={<NotificationsCenter />} />
    </>
);

export default notificationRoutes;
