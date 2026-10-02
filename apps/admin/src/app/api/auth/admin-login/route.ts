import { NextRequest, NextResponse } from 'next/server';
import { SUPER_ADMIN_CREDENTIALS, generateToken, ADMIN_COOKIE_NAME } from '@/lib/auth';
import { AuditService } from '@/services/auditService';

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { email, password, rememberMe } = body;

    if (!email || !password) {
      return NextResponse.json(
        { success: false, error: 'Email and password are required' },
        { status: 400 }
      );
    }

    // Check against Super Admin credentials
    const isSuperAdmin =
      email.toLowerCase().trim() === SUPER_ADMIN_CREDENTIALS.email.toLowerCase() &&
      password === SUPER_ADMIN_CREDENTIALS.password;

    if (!isSuperAdmin) {
      await AuditService.logAction(
        email || 'Unknown Actor',
        'ADMIN_LOGIN_FAILED',
        'auth',
        `Failed admin authentication attempt for: ${email}`,
        'warning'
      );

      return NextResponse.json(
        { success: false, error: 'Invalid administrative credentials' },
        { status: 401 }
      );
    }

    // Generate Admin JWT Token
    const payload = {
      userId: 'admin_root_001',
      email: SUPER_ADMIN_CREDENTIALS.email,
      name: SUPER_ADMIN_CREDENTIALS.name,
      role: SUPER_ADMIN_CREDENTIALS.role,
    };

    const expiresIn = rememberMe ? '30d' : '24h';
    const token = generateToken(payload, expiresIn);

    // Audit log
    await AuditService.logAction(
      SUPER_ADMIN_CREDENTIALS.name,
      'ADMIN_LOGIN_SUCCESS',
      'auth',
      `SuperAdmin session initiated from IP: ${req.headers.get('x-forwarded-for') || '127.0.0.1'}`
    );

    const response = NextResponse.json({
      success: true,
      data: {
        user: payload,
        token,
      },
    });

    // Set secure HTTP-only cookie
    const maxAge = rememberMe ? 30 * 24 * 60 * 60 : 24 * 60 * 60;
    response.cookies.set({
      name: ADMIN_COOKIE_NAME,
      value: token,
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'lax',
      path: '/',
      maxAge,
    });

    return response;
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Internal authentication error' },
      { status: 500 }
    );
  }
}
