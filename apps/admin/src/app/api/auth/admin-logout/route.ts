import { NextRequest, NextResponse } from 'next/server';
import { ADMIN_COOKIE_NAME } from '@/lib/auth';
import { AuditService } from '@/services/auditService';

export async function POST(req: NextRequest) {
  try {
    await AuditService.logAction(
      'SuperAdmin',
      'ADMIN_LOGOUT',
      'auth',
      'SuperAdmin explicitly terminated active administrative session'
    );

    const response = NextResponse.json({
      success: true,
      message: 'Logged out successfully',
    });

    response.cookies.delete(ADMIN_COOKIE_NAME);
    return response;
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Logout failed' },
      { status: 500 }
    );
  }
}
