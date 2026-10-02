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
      'Admin User',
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

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Habit ID is required' }, { status: 400 });
    }

    const success = await HabitService.deleteHabitBlueprint(id);
    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete habit blueprint' },
      { status: 500 }
    );
  }
}
