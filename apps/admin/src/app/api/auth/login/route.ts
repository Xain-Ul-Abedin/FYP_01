import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import StudentProfile from '@/models/StudentProfile';
import { comparePassword, generateToken } from '@/lib/auth';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { email, password } = body;

    if (!email || !password) {
      return NextResponse.json(
        { error: 'Email and password are required' },
        { status: 400 }
      );
    }

    const normalizedEmail = email.toLowerCase().trim();
    const user = await User.findOne({ email: normalizedEmail }).populate('studentProfile');

    if (!user) {
      return NextResponse.json(
        { error: 'Invalid email or password credentials' },
        { status: 401 }
      );
    }

    const isMatch = await comparePassword(password, user.passwordHash);
    if (!isMatch) {
      return NextResponse.json(
        { error: 'Invalid email or password credentials' },
        { status: 401 }
      );
    }

    // Update last login timestamp
    user.lastLoginAt = new Date();
    await user.save();

    const profile = user.studentProfile as any;
    const token = generateToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
      studentProfileId: profile ? profile._id.toString() : undefined,
    });

    return NextResponse.json(
      {
        message: 'Sign in successful',
        token,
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
        },
      },
      { status: 200 }
    );
  } catch (error: any) {
    console.error('Login API Error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal server error during login' },
      { status: 500 }
    );
  }
}
