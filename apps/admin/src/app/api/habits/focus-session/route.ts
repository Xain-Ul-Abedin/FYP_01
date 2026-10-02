import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { FocusSession } from '@/models/FocusSession';
import { StudentProfile } from '@/models/StudentProfile';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { sessionType, durationMinutes, notes } = body;

    const duration = Number(durationMinutes) || 25;
    const sparksEarned = duration >= 50 ? 50 : 25;
    const xpEarned = duration >= 50 ? 100 : 50;

    const session = await FocusSession.create({
      sessionType: sessionType || 'pomodoro',
      durationMinutes: duration,
      sparksEarned,
      xpEarned,
      notes: notes || '',
      completedAt: new Date(),
    });

    // Increment sparks on default profile if available
    const profile = await StudentProfile.findOne();
    if (profile) {
      profile.sparksBalance = (profile.sparksBalance || 100) + sparksEarned;
      await profile.save();
    }

    return NextResponse.json(
      {
        success: true,
        data: {
          id: session._id.toString(),
          sessionType: session.sessionType,
          durationMinutes: session.durationMinutes,
          sparksEarned: session.sparksEarned,
          xpEarned: session.xpEarned,
          completedAt: session.completedAt.toISOString(),
        },
      },
      { status: 201 }
    );
  } catch (error: any) {
    console.error('Failed to log focus session:', error);
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
