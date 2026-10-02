import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import StudentProfile from '@/models/StudentProfile';
import { verifyToken } from '@/lib/auth';

export const dynamic = 'force-dynamic';

export async function GET(req: NextRequest) {
  try {
    const authHeader = req.headers.get('authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return NextResponse.json(
        { error: 'Unauthorized. Bearer token missing.' },
        { status: 401 }
      );
    }

    const token = authHeader.split(' ')[1];
    const payload = verifyToken(token);

    if (!payload) {
      return NextResponse.json(
        { error: 'Invalid or expired session token' },
        { status: 401 }
      );
    }

    await connectToDatabase();
    const user = await User.findById(payload.userId).populate('studentProfile');

    if (!user) {
      return NextResponse.json(
        { error: 'User account not found' },
        { status: 404 }
      );
    }

    const profile = user.studentProfile as any;

    return NextResponse.json(
      {
        user: {
          id: user._id,
          name: profile?.name || 'Syncra Student',
          email: user.email,
          rollNo: profile?.rollNo || '24-ST-038',
          university: profile?.university || 'Punjab Tianjin University of Technology',
          major: profile?.major || 'Software Engineering Technology',
          role: user.role,
          isVerified: user.isVerified,
          sparksBalance: profile?.sparksBalance || 100,
          currentStreak: profile?.currentStreak || 1,
          longestStreak: profile?.longestStreak || 1,
        },
      },
      { status: 200 }
    );
  } catch (error: any) {
    console.error('Auth /me API Error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
