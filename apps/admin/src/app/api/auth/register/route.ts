import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import StudentProfile from '@/models/StudentProfile';
import OtpChallenge from '@/models/OtpChallenge';
import { hashPassword, generateToken, generateOtpCode } from '@/lib/auth';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { name, email, rollNo, university, major, password } = body;

    if (!email || !password || !name || !rollNo) {
      return NextResponse.json(
        { error: 'Missing required student registration fields' },
        { status: 400 }
      );
    }

    const normalizedEmail = email.toLowerCase().trim();
    const existingUser = await User.findOne({ email: normalizedEmail });

    if (existingUser) {
      return NextResponse.json(
        { error: 'An account with this email already exists' },
        { status: 409 }
      );
    }

    // 1. Create StudentProfile document
    const studentProfile = await StudentProfile.create({
      name: name.trim(),
      rollNo: rollNo.trim().toUpperCase(),
      university: university?.trim() || 'Punjab Tianjin University of Technology',
      major: major?.trim() || 'Software Engineering Technology',
      sparksBalance: 100,
      currentStreak: 1,
      longestStreak: 1,
    });

    // 2. Hash password & create User document
    const passwordHash = await hashPassword(password);
    const user = await User.create({
      email: normalizedEmail,
      passwordHash,
      role: 'student',
      isVerified: false,
      studentProfile: studentProfile._id,
      lastLoginAt: new Date(),
    });

    // 3. Generate 6-Digit OTP Challenge
    const rawOtp = generateOtpCode();
    const codeHash = await hashPassword(rawOtp);
    await OtpChallenge.create({
      email: normalizedEmail,
      codeHash,
      purpose: 'registration',
      expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 minutes
    });

    // 4. Generate Session Token
    const token = generateToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
      studentProfileId: studentProfile._id.toString(),
    });

    return NextResponse.json(
      {
        message: 'Account created successfully. Verification code dispatched.',
        token,
        user: {
          id: user._id,
          name: studentProfile.name,
          email: user.email,
          rollNo: studentProfile.rollNo,
          university: studentProfile.university,
          major: studentProfile.major,
          role: user.role,
          isVerified: user.isVerified,
          sparksBalance: studentProfile.sparksBalance,
          currentStreak: studentProfile.currentStreak,
        },
        // For development/demo purposes
        demoOtp: rawOtp,
      },
      { status: 201 }
    );
  } catch (error: any) {
    console.error('Registration API Error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal server error during registration' },
      { status: 500 }
    );
  }
}
