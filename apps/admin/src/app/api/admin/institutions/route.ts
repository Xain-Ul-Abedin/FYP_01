import { NextRequest, NextResponse } from 'next/server';
import { InstitutionService } from '@/services/institutionService';
import { AuditService } from '@/services/auditService';

export async function GET() {
  try {
    const list = await InstitutionService.getAllInstitutions();
    return NextResponse.json({ success: true, count: list.length, data: list });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch institutions' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await InstitutionService.createInstitution(body);

    await AuditService.logAction(
      'Admin User',
      'CREATE_INSTITUTION',
      'institutions',
      `Registered new campus: ${created.name} (${created.code})`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create institution' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Institution ID is required' }, { status: 400 });
    }

    const updated = await InstitutionService.updateInstitution(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Institution not found' }, { status: 404 });
    }

    await AuditService.logAction(
      'Admin User',
      'UPDATE_INSTITUTION',
      'institutions',
      `Updated institutional metadata for ${updated.name}`
    );

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update institution' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Institution ID is required' }, { status: 400 });
    }

    const success = await InstitutionService.deleteInstitution(id);
    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete institution' },
      { status: 500 }
    );
  }
}
