import { NextRequest, NextResponse } from 'next/server';
import { SquadService } from '@/services/squadService';
import { AuditService } from '@/services/auditService';

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const university = searchParams.get('university') || undefined;
    const search = searchParams.get('search') || undefined;

    const squads = await SquadService.getAllSquads({ university, search });
    return NextResponse.json({ success: true, count: squads.length, data: squads });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch squads' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await SquadService.createSquad(body);

    await AuditService.logAction(
      'Xain Wolf',
      'CREATE_SQUAD',
      'squads',
      `Registered study squad: ${created.name} (${created.institutionCode})`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create squad' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Squad ID is required' }, { status: 400 });
    }

    const updated = await SquadService.updateSquad(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Squad not found' }, { status: 404 });
    }

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update squad' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Squad ID is required' }, { status: 400 });
    }

    const success = await SquadService.deleteSquad(id);
    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete squad' },
      { status: 500 }
    );
  }
}
