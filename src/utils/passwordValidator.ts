const MIN_LENGTH = 8;
const SPECIAL_CHAR_REGEX = /[^A-Za-z0-9]/;
const UPPERCASE_REGEX = /[A-Z]/;
const LOWERCASE_REGEX = /[a-z]/;
const DIGIT_REGEX = /[0-9]/;

export interface PasswordValidationResult {
  valid: boolean;
  errors: string[];
}

export const validatePassword = (password: string): PasswordValidationResult => {
  const errors: string[] = [];

  if (password.length < MIN_LENGTH) {
    errors.push(`Password must contain at least ${MIN_LENGTH} characters`);
  }

  if (!SPECIAL_CHAR_REGEX.test(password)) {
    errors.push('Password must include at least one special character');
  }

  if (!UPPERCASE_REGEX.test(password)) {
    errors.push('Password must include at least one uppercase letter');
  }

  if (!LOWERCASE_REGEX.test(password)) {
    errors.push('Password must include at least one lowercase letter');
  }

  if (!DIGIT_REGEX.test(password)) {
    errors.push('Password must include at least one number');
  }

  return {
    valid: errors.length === 0,
    errors
  };
};

export const assertStrongPassword = (password: string) => {
  const { valid, errors } = validatePassword(password);
  if (!valid) {
    throw new Error(errors.join('. '));
  }
};
