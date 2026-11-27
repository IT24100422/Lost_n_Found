// Form input validation helpers

export const isValidEmail = (email) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);

export const isRequired = (value) => value !== null && value !== undefined && value.toString().trim() !== '';

export const isMinLength = (value, min) => value && value.length >= min;

export const isMaxLength = (value, max) => !value || value.length <= max;
