import { NextRequest, NextResponse } from 'next/server';
import { StudentService } from '@/services/studentService';

export async function GET(request: NextRequest) {
  try {
    const studentId = request.nextUrl.searchParams.get('studentId');
    let student;
    if (studentId) {
      student = await StudentService.getStudentById(studentId);
    }
    if (!student) {
      student = await StudentService.getPrimaryStudent();
    }

    return NextResponse.json({
      success: true,
      data: student,
    });
  } catch (error) {
    return NextResponse.json(
      { success: false, error: 'Failed to fetch student profile', details: String(error) },
      { status: 500 }
    );
  }
}

export async function PUT(request: NextRequest) {
  try {
    const body = await request.json();
    const studentId = body.studentId || 'std_001';

    const updated = await StudentService.updateStudent(studentId, {
      name: body.name,
      gender: body.gender,
      phoneNumber: body.phoneNumber,
      dob: body.dob,
      avatarMode: body.avatarMode,
      selectedPfp: body.selectedPfp,
      avatarConfig: typeof body.avatarConfig === 'object' ? JSON.stringify(body.avatarConfig) : body.avatarConfig,
      avatarStyle: body.avatarMode === 'pfp' ? body.selectedPfp : 'custom_vector',
    });

    if (!updated) {
      return NextResponse.json(
        { success: false, error: 'Student not found' },
        { status: 404 }
      );
    }

    return NextResponse.json({
      success: true,
      message: 'Profile updated successfully',
      data: updated,
    });
  } catch (error) {
    return NextResponse.json(
      { success: false, error: 'Failed to update student profile', details: String(error) },
      { status: 500 }
    );
  }
}
