import { NextResponse } from 'next/server';
import { StoreService } from '@/services/storeService';

export const dynamic = 'force-dynamic';

export async function GET() {
  try {
    const items = await StoreService.getAllItems();
    return NextResponse.json({
      success: true,
      data: items,
      count: items.length,
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        success: false,
        message: 'Failed to retrieve store items',
        error: error.message,
      },
      { status: 500 }
    );
  }
}
