import { NextRequest, NextResponse } from 'next/server';
import { StoreService } from '@/services/storeService';
import { AuditService } from '@/services/auditService';

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const category = searchParams.get('category') || undefined;
    const search = searchParams.get('search') || undefined;

    const items = await StoreService.getAllItems({ category, search });
    return NextResponse.json({ success: true, count: items.length, data: items });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch store items' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await StoreService.createItem(body);

    await AuditService.logAction(
      'Admin User',
      'CREATE_STORE_ITEM',
      'store',
      `Published new store item: ${created.title} (${created.sparksCost} Sparks)`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create store item' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Store Item ID is required' }, { status: 400 });
    }

    const updated = await StoreService.updateItem(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Item not found' }, { status: 404 });
    }

    await AuditService.logAction(
      'Admin User',
      'UPDATE_STORE_ITEM',
      'store',
      `Modified store item: ${updated.title}`
    );

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update store item' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Item ID is required' }, { status: 400 });
    }

    const success = await StoreService.deleteItem(id);
    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete store item' },
      { status: 500 }
    );
  }
}
