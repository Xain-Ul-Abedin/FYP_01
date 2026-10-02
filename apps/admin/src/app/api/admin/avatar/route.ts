import { NextRequest, NextResponse } from 'next/server';
import { AvatarService } from '@/services/avatarService';
import { AuditService } from '@/services/auditService';

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const category = searchParams.get('category') || undefined;
    const rarity = searchParams.get('rarity') || undefined;
    const gender = searchParams.get('gender') || undefined;
    const search = searchParams.get('search') || undefined;

    const assets = await AvatarService.getAllAssets({ category, rarity, gender, search });
    return NextResponse.json({ success: true, count: assets.length, data: assets });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch avatar assets' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await AvatarService.createAsset(body);

    await AuditService.logAction(
      'Admin User',
      'CREATE_AVATAR_ASSET',
      'avatar',
      `Registered new avatar styling asset: ${created.title} (${created.category})`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create avatar asset' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Asset ID is required' }, { status: 400 });
    }

    const updated = await AvatarService.updateAsset(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Asset not found' }, { status: 404 });
    }

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update avatar asset' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Asset ID is required' }, { status: 400 });
    }

    const success = await AvatarService.deleteAsset(id);
    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete avatar asset' },
      { status: 500 }
    );
  }
}
