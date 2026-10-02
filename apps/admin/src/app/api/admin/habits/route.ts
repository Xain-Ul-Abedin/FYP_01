import { NextRequest, NextResponse } from 'next/server';
import { HabitService } from '@/services/habitService';
import { AuditService } from '@/services/auditService';

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const category = searchParams.get('category') || undefined;
    const search = searchParams.get('search') || undefined;

    const list = await HabitService.getAllHabitBlueprints({ category, search });
    return NextResponse.json({ success: true, count: list.length, data: list });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch habit blueprints' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await HabitService.createHabitBlueprint(body);

    await AuditService.logAction(
      'Xain Wolf',
      'CREATE_HABIT_BLUEPRINT',
      'habits',
      `Published new habit blueprint: ${created.title} (${created.category})`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create habit blueprint' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Habit ID is required' }, { status: 400 });
    }

    const updated = await HabitService.updateHabitBlueprint(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Habit not found' }, { status: 404 });
    }

    await AuditService.logAction(
      'Xain Wolf',
      'UPDATE_HABIT_BLUEPRINT',
      'habits',
      `Updated habit blueprint: ${updated.title}`
    );

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update habit blueprint' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Habit ID is required' }, { status: 400 });
    }

    const habit = await HabitService.getHabitById(id);
    const success = await HabitService.deleteHabitBlueprint(id);

    if (success && habit) {
      await AuditService.logAction(
        'Xain Wolf',
        'DELETE_HABIT_BLUEPRINT',
        'habits',
        `Removed habit blueprint: ${habit.title}`,
        'warning'
      );
    }

    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete habit blueprint' },
      { status: 500 }
    );
  }
}
