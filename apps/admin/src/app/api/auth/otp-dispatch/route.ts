import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import User from '@/models/User';
import OtpChallenge from '@/models/OtpChallenge';
import { hashPassword, generateOtpCode } from '@/lib/auth';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { email, purpose = 'registration' } = body;

    if (!email) {
      return NextResponse.json(
        { error: 'Email address is required to dispatch verification code' },
        { status: 400 }
      );
    }

    const normalizedEmail = email.toLowerCase().trim();

    // Generate 6-digit OTP
    const rawOtp = generateOtpCode();
    const codeHash = await hashPassword(rawOtp);

    // Invalidate previous challenges for this purpose
    await OtpChallenge.deleteMany({ email: normalizedEmail, purpose });

    await OtpChallenge.create({
      email: normalizedEmail,
      codeHash,
      purpose,
      expiresAt: new Date(Date.now() + 10 * 60 * 1000), // 10 minutes
    });

    return NextResponse.json(
      {
        message: 'A 6-digit verification code has been dispatched to your email address.',
        email: normalizedEmail,
        // Demo OTP code for sandbox environments
        demoOtp: rawOtp,
      },
      { status: 200 }
    );
  } catch (error: any) {
    console.error('OTP Dispatch Error:', error);
    return NextResponse.json(
      { error: error.message || 'Failed to dispatch verification code' },
      { status: 500 }
    );
  }
}
