import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

export const JWT_SECRET = process.env.JWT_SECRET || 'syncra-development-secret-key-2026-ptut-admin';
export const ADMIN_COOKIE_NAME = 'syncra_admin_token';
export const JWT_EXPIRES_IN = '7d';

// Single hardcoded Super Admin credentials for enterprise portal governance
export const SUPER_ADMIN_CREDENTIALS = {
  email: 'superadmin@syncra.edu',
  password: 'SyncraAdmin#2026!',
  name: 'Siesta Orchestrator',
  role: 'superadmin',
  department: 'System Architecture & Operations',
};

export interface TokenPayload {
  userId: string;
  email: string;
  role: string;
  name?: string;
  studentProfileId?: string;
}

export async function hashPassword(password: string): Promise<string> {
  const salt = await bcrypt.genSalt(10);
  return bcrypt.hash(password, salt);
}

export async function comparePassword(password: string, hash: string): Promise<boolean> {
  return bcrypt.compare(password, hash);
}

export function generateToken(payload: TokenPayload, expiresIn: string = JWT_EXPIRES_IN): string {
  return jwt.sign(payload, JWT_SECRET, { expiresIn: expiresIn as any });
}

export function verifyToken(token: string): TokenPayload | null {
  try {
    return jwt.verify(token, JWT_SECRET) as TokenPayload;
  } catch {
    return null;
  }
}

export function generateOtpCode(): string {
  const code = Math.floor(100000 + Math.random() * 900000).toString();
  return code;
}
