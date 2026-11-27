import { Route } from 'react-router-dom';
import StudentHome from '../pages/student/StudentHome';
import ReportLostForm from '../pages/student/ReportLostForm';
import ReportFoundForm from '../pages/student/ReportFoundForm';
import MyReports from '../pages/student/MyReports';
import MatchNotification from '../pages/student/MatchNotification';
import ClaimStatus from '../pages/student/ClaimStatus';
import ProfilePage from '../pages/student/ProfilePage';

const studentRoutes = (
    <>
        <Route path="/" element={<StudentHome />} />
        <Route path="/report-lost" element={<ReportLostForm />} />
        <Route path="/report-found" element={<ReportFoundForm />} />
        <Route path="/my-reports" element={<MyReports />} />
        <Route path="/match/:matchId" element={<MatchNotification />} />
        <Route path="/claim/:claimId" element={<ClaimStatus />} />
        <Route path="/profile" element={<ProfilePage />} />
    </>
);

export default studentRoutes;
