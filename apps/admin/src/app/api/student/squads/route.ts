import { NextRequest, NextResponse } from 'next/server';
import { SquadService } from '@/services/squadService';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  try {
    const search = request.nextUrl.searchParams.get('search') || undefined;
    const university = request.nextUrl.searchParams.get('university') || undefined;

    const squads = await SquadService.getAllSquads({ search, university });
    return NextResponse.json({
      success: true,
      data: squads,
      count: squads.length,
    });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, message: 'Failed to retrieve study squads', error: error.message },
      { status: 500 }
    );
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const created = await SquadService.createSquad({
      name: body.name,
      tagline: body.tagline || body.motto,
      motto: body.motto || body.tagline,
      university: body.university,
      department: body.department,
      leaderName: body.leaderName || 'Zain Ul Abedin',
      leaderStudentName: body.leaderName || 'Zain Ul Abedin',
      weeklyTargetHours: body.weeklyTargetHours || 40,
      maxMembers: body.maxMembers || 8,
    });

    return NextResponse.json(
      { success: true, message: 'Study squad created successfully', data: created },
      { status: 201 }
    );
  } catch (error: any) {
    return NextResponse.json(
      { success: false, message: 'Failed to create study squad', error: error.message },
      { status: 500 }
    );
  }
}
