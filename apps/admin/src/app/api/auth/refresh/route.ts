import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import { generateToken, verifyToken } from '@/lib/auth';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { refreshToken } = body;

    if (!refreshToken) {
      return NextResponse.json(
        { error: 'Refresh token is required' },
        { status: 400 }
      );
    }

    const payload = verifyToken(refreshToken);
    if (!payload) {
      return NextResponse.json(
        { error: 'Invalid or expired refresh token' },
        { status: 401 }
      );
    }

    const user = await User.findById(payload.userId).populate('studentProfile');
    if (!user) {
      return NextResponse.json(
        { error: 'User not found' },
        { status: 404 }
      );
    }

    const profile = user.studentProfile as any;
    const newToken = generateToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
      studentProfileId: profile ? profile._id.toString() : undefined,
    });

    return NextResponse.json(
      {
        message: 'Session refreshed successfully',
        accessToken: newToken,
        refreshToken: refreshToken,
        user: {
          id: user._id,
          name: profile?.name || 'Syncra Student',
          email: user.email,
          rollNo: profile?.rollNo || '24-ST-038',
          university: profile?.university || 'Punjab Tianjin University of Technology',
          major: profile?.major || 'Software Engineering Technology',
          role: user.role,
          isVerified: user.isVerified,
        },
      },
      { status: 200 }
    );
  } catch (error: any) {
    console.error('Refresh Token API Error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
