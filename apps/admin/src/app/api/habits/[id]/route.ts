import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { Habit } from '@/models/Habit';

export const dynamic = 'force-dynamic';

export async function PUT(
  req: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    await connectToDatabase();
    const habitId = params.id;
    const body = await req.json();

    const habit = await Habit.findById(habitId);
    if (!habit) {
      return NextResponse.json(
        { success: false, error: 'Habit not found' },
        { status: 404 }
      );
    }

    if (body.title) habit.title = body.title.trim();
    if (body.category) habit.category = body.category.trim();
    if (body.targetDurationMinutes) habit.targetDurationMinutes = Number(body.targetDurationMinutes);
    if (body.isCompleted !== undefined) habit.isCompleted = Boolean(body.isCompleted);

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
      },
    });
  } catch (error: any) {
    console.error('Failed to update habit:', error);
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}

export async function DELETE(
  req: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    await connectToDatabase();
    const habitId = params.id;

    const deleted = await Habit.findByIdAndDelete(habitId);
    if (!deleted) {
      return NextResponse.json(
        { success: false, error: 'Habit not found' },
        { status: 404 }
      );
    }

    return NextResponse.json({
      success: true,
      message: 'Habit deleted successfully',
    });
  } catch (error: any) {
    console.error('Failed to delete habit:', error);
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
