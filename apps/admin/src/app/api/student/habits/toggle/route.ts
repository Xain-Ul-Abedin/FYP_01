import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { Habit } from '@/models/Habit';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { habitId, isCompleted } = body;

    if (!habitId) {
      return NextResponse.json(
        { success: false, error: 'habitId is required' },
        { status: 400 }
      );
    }

    let habit = await Habit.findById(habitId);
    if (!habit) {
      return NextResponse.json(
        { success: false, error: 'Habit not found' },
        { status: 404 }
      );
    }

    const newCompleted = isCompleted !== undefined ? Boolean(isCompleted) : !habit.isCompleted;
    habit.isCompleted = newCompleted;
    if (newCompleted) {
      habit.streakCount = (habit.streakCount || 0) + 1;
      habit.lastCompletedDate = new Date();
    } else {
      habit.streakCount = Math.max(0, (habit.streakCount || 1) - 1);
    }

    await habit.save();

    return NextResponse.json({
      success: true,
      data: {
        id: habit._id.toString(),
        title: habit.title,
        category: habit.category,
        targetDurationMinutes: habit.targetDurationMinutes,
        isCompleted: habit.isCompleted,
        streakCount: habit.streakCount,
        lastCompletedDate: habit.lastCompletedDate?.toISOString() || null,
      },
    });
  } catch (error: any) {
    console.error('Failed to toggle habit:', error);
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
