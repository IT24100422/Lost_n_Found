import { Route } from 'react-router-dom';
import AnalyticsDashboard from '../pages/analytics/AnalyticsDashboard';

const analyticsRoutes = (
    <>
        <Route path="/analytics" element={<AnalyticsDashboard />} />
    </>
);

export default analyticsRoutes;
