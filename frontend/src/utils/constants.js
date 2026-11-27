// Shared enums — keep in sync with api-contract.md and backend enums
// Changes here require Frontend Lead review

export const ROLES = {
    STUDENT: 'STUDENT',
    SECURITY: 'SECURITY',
    ADMIN: 'ADMIN',
};

export const FOUND_ITEM_STATUS = {
    PENDING_HANDOVER: 'PENDING_HANDOVER',
    IN_SECURITY_CUSTODY: 'IN_SECURITY_CUSTODY',
    RETURNED: 'RETURNED',
    EXPIRED: 'EXPIRED',
};

export const LOST_TICKET_STATUS = {
    OPEN: 'OPEN',
    MATCHED: 'MATCHED',
    CLOSED: 'CLOSED',
};

export const CLAIM_STATUS = {
    CLAIM_REQUESTED: 'CLAIM_REQUESTED',
    APPROVED: 'APPROVED',
    REJECTED: 'REJECTED',
    RETURNED: 'RETURNED',
};

export const CONFIDENCE_BAND = {
    HIGH: 'HIGH',
    MEDIUM: 'MEDIUM',
    LOW: 'LOW',
};

export const CATEGORIES = [
    'WALLET', 'PHONE', 'LAPTOP', 'KEYS',
    'BAG', 'ID_CARD', 'BOTTLE', 'OTHER',
];

export const LOCATION_ZONES = [
    'MAIN_BUILDING', 'LIBRARY', 'CAFETERIA', 'LAB_BLOCK',
    'PARKING', 'SPORTS', 'OTHER',
];

// Status → color mapping for StatusBadge component
export const STATUS_COLORS = {
    OPEN: 'var(--warning)',
    PENDING_HANDOVER: 'var(--warning)',
    IN_SECURITY_CUSTODY: 'var(--info)',
    MATCHED: 'var(--matched)',
    CLAIM_REQUESTED: '#F59E0B',
    RETURNED: 'var(--success)',
    CLOSED: 'var(--success)',
    EXPIRED: 'var(--error)',
    REJECTED: 'var(--error)',
    APPROVED: 'var(--success)',
};

export const NOTIFICATION_TYPE = {
    MATCH_ALERT: 'MATCH_ALERT',
    REMINDER: 'REMINDER',
    CUSTODY_UPDATE: 'CUSTODY_UPDATE',
    SYSTEM_WARNING: 'SYSTEM_WARNING',
};

export const NOTIFICATION_TYPE_LABELS = {
    MATCH_ALERT: 'Match Alert',
    REMINDER: 'Reminder',
    CUSTODY_UPDATE: 'Custody Update',
    SYSTEM_WARNING: 'System Warning',
};
