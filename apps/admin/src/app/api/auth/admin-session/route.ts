import { NextRequest, NextResponse } from 'next/server';
import { verifyToken, ADMIN_COOKIE_NAME, SUPER_ADMIN_CREDENTIALS } from '@/lib/auth';

export async function GET(req: NextRequest) {
  try {
    const token = req.cookies.get(ADMIN_COOKIE_NAME)?.value;

    if (!token) {
      return NextResponse.json(
        { success: false, authenticated: false, error: 'No active admin session' },
        { status: 401 }
      );
    }

    const payload = verifyToken(token);
    if (!payload || payload.role !== 'superadmin') {
      return NextResponse.json(
        { success: false, authenticated: false, error: 'Session token invalid or expired' },
        { status: 401 }
      );
    }

    return NextResponse.json({
      success: true,
      authenticated: true,
      data: {
        userId: payload.userId,
        email: payload.email,
        name: payload.name || SUPER_ADMIN_CREDENTIALS.name,
        role: payload.role,
        department: SUPER_ADMIN_CREDENTIALS.department,
      },
    });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, authenticated: false, error: error.message || 'Session verification failed' },
      { status: 500 }
    );
  }
}
