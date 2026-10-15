import { NextRequest, NextResponse } from 'next/server';
import { StoreService } from '@/services/storeService';
import { StudentService } from '@/services/studentService';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const {
      itemId,
      studentId = 'std_001',
      rollNo,
      paymentMethod = 'sparks',
    } = body;

    if (!itemId) {
      return NextResponse.json(
        {
          success: false,
          message: 'Item ID is required',
        },
        { status: 400 }
      );
    }

    let targetStudent = await StudentService.getStudentById(studentId);
    if (!targetStudent && rollNo) {
      const all = await StudentService.getAllStudents();
      targetStudent = all.find((s) => s.rollNo === rollNo) || null;
    }
    if (!targetStudent) {
      targetStudent = await StudentService.getPrimaryStudent();
    }

    const result = await StoreService.purchaseItem(
      itemId,
      targetStudent.id,
      paymentMethod as 'sparks' | 'card' | 'wallet'
    );

    if (!result.success) {
      return NextResponse.json(
        {
          success: false,
          message: result.message,
        },
        { status: 400 }
      );
    }

    return NextResponse.json({
      success: true,
      message: result.message,
      data: result.data,
      remainingSparks: result.data?.student?.sparksBalance ?? 0,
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
