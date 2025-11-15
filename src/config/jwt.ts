import jwt from 'jsonwebtoken';

const JWT_SECRET = process.env.JWT_SECRET || 'dev-jwt-secret-key-minimum-32-characters-long-for-security';
const JWT_REFRESH_SECRET = process.env.JWT_REFRESH_SECRET || 'dev-refresh-secret-key-minimum-32-characters-long-for-security';
const ACCESS_TOKEN_EXPIRY = process.env.JWT_ACCESS_TOKEN_EXPIRY || '15m';
const REFRESH_TOKEN_EXPIRY = process.env.JWT_REFRESH_TOKEN_EXPIRY || '7d';

export interface TokenPayload {
  userId: string;
  email: string;
}

export function generateAccessToken(payload: TokenPayload): string {
  return jwt.sign(payload, JWT_SECRET, { expiresIn: ACCESS_TOKEN_EXPIRY });
}

export function generateRefreshToken(): string {
  return jwt.sign({}, JWT_REFRESH_SECRET, { expiresIn: REFRESH_TOKEN_EXPIRY });
}

export function verifyAccessToken(token: string): TokenPayload {
  return jwt.verify(token, JWT_SECRET) as TokenPayload;
}

export function verifyRefreshToken(token: string): boolean {
  try {
    jwt.verify(token, JWT_REFRESH_SECRET);
    return true;
  } catch {
    return false;
  }
}

export function getAccessTokenExpiry(): number {
  // Return expiry in seconds (15 minutes = 900 seconds)
  return 15 * 60;
}

export function getRefreshTokenExpiry(): Date {
  // Return expiry date (7 days from now)
  const expiry = new Date();
  expiry.setDate(expiry.getDate() + 7);
  return expiry;
}

