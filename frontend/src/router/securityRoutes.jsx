import { Route } from 'react-router-dom';
import SecurityHome from '../pages/security/SecurityHome';
import PendingHandoverQueue from '../pages/security/PendingHandoverQueue';
import ActiveMatchesQueue from '../pages/security/ActiveMatchesQueue';
import ClaimRequestsQueue from '../pages/security/ClaimRequestsQueue';
import ReferenceCodeSearch from '../pages/security/ReferenceCodeSearch';

const securityRoutes = (
    <>
        <Route path="/security" element={<SecurityHome />} />
        <Route path="/security/pending" element={<PendingHandoverQueue />} />
        <Route path="/security/matches" element={<ActiveMatchesQueue />} />
        <Route path="/security/claims" element={<ClaimRequestsQueue />} />
        <Route path="/security/search" element={<ReferenceCodeSearch />} />
    </>
);

export default securityRoutes;
