import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { Habit } from '@/models/Habit';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { title, category, targetDurationMinutes } = body;

    if (!title || typeof title !== 'string' || title.trim().length === 0) {
      return NextResponse.json(
        { success: false, error: 'Valid sprint title is required' },
        { status: 400 }
      );
    }

    const habit = await Habit.create({
      title: title.trim(),
      category: category || 'Study',
      targetDurationMinutes: Number(targetDurationMinutes) || 25,
      isCompleted: false,
      streakCount: 0,
    });

    return NextResponse.json(
      {
        success: true,
        data: {
          id: habit._id.toString(),
          title: habit.title,
          category: habit.category,
          targetDurationMinutes: habit.targetDurationMinutes,
          isCompleted: habit.isCompleted,
          streakCount: habit.streakCount,
          lastCompletedDate: null,
        },
      },
      { status: 201 }
    );
  } catch (error: any) {
    console.error('Failed to create habit:', error);
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
