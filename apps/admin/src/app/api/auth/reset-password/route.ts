import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import OtpChallenge from '@/models/OtpChallenge';
import { hashPassword } from '@/lib/auth';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { email, newPassword, resetCode } = body;

    if (!email || !newPassword || !resetCode) {
      return NextResponse.json(
        { error: 'Email, new password, and reset code are required' },
        { status: 400 }
      );
    }

    const normalizedEmail = email.toLowerCase().trim();

    // Verify OTP challenge
    const challenge = await OtpChallenge.findOne({
      email: normalizedEmail,
      code: resetCode.trim(),
      purpose: 'password_reset',
      isUsed: false,
      expiresAt: { $gt: new Date() },
    });

    if (!challenge) {
      return NextResponse.json(
        { error: 'Invalid or expired password reset code' },
        { status: 400 }
      );
    }

    const user = await User.findOne({ email: normalizedEmail });
    if (!user) {
      return NextResponse.json(
        { error: 'User account not found' },
        { status: 404 }
      );
    }

    // Update password
    user.passwordHash = await hashPassword(newPassword);
    await user.save();

    // Mark challenge as used
    challenge.isUsed = true;
    await challenge.save();

    return NextResponse.json(
      { message: 'Password has been reset successfully' },
      { status: 200 }
    );
  } catch (error: any) {
    console.error('Reset Password API Error:', error);
    return NextResponse.json(
      { error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
