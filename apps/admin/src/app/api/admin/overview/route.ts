import { NextResponse } from 'next/server';
import { AnalyticsService } from '@/services/analyticsService';

export async function GET() {
  try {
    const metrics = await AnalyticsService.getOverviewMetrics();
    return NextResponse.json({ success: true, data: metrics });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch overview metrics' },
      { status: 500 }
    );
  }
}
