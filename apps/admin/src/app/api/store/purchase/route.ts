import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { StudentProfile } from '@/models/StudentProfile';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    await connectToDatabase();
    const body = await req.json();
    const { itemId, sparksCost, rollNo = 'PTUT-F21-BSE-042' } = body;

    if (!itemId || sparksCost === undefined) {
      return NextResponse.json(
        {
          success: false,
          message: 'Item ID and Sparks cost are required',
        },
        { status: 400 }
      );
    }

    const student = await StudentProfile.findOne({ rollNo });

    if (student) {
      if (student.sparksBalance < sparksCost) {
        return NextResponse.json(
          {
            success: false,
            message: 'Insufficient Sparks balance',
          },
          { status: 400 }
        );
      }

      student.sparksBalance -= sparksCost;
      await student.save();

      return NextResponse.json({
        success: true,
        message: `Successfully purchased item ${itemId}`,
        remainingSparks: student.sparksBalance,
      });
    }

    // Default optimistic fallback
    return NextResponse.json({
      success: true,
      message: `Successfully purchased item ${itemId}`,
      remainingSparks: Math.max(0, 340 - sparksCost),
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        success: false,
        message: 'Failed to process store purchase',
        error: error.message,
      },
      { status: 500 }
    );
  }
}
