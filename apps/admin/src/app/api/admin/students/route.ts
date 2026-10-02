import { NextRequest, NextResponse } from 'next/server';
import { StudentService } from '@/services/studentService';
import { AuditService } from '@/services/auditService';

export async function GET(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const search = searchParams.get('search') || undefined;
    const university = searchParams.get('university') || undefined;
    const major = searchParams.get('major') || undefined;
    const status = searchParams.get('status') || undefined;

    const students = await StudentService.getAllStudents({
      search,
      university,
      major,
      status,
    });

    return NextResponse.json({ success: true, count: students.length, data: students });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch students' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const created = await StudentService.createStudent(body);

    await AuditService.logAction(
      'Xain Wolf',
      'CREATE_STUDENT',
      'students',
      `Enrolled new student: ${created.name} (${created.rollNo})`
    );

    return NextResponse.json({ success: true, data: created }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to create student' },
      { status: 400 }
    );
  }
}

export async function PUT(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...updates } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Student ID is required' }, { status: 400 });
    }

    const updated = await StudentService.updateStudent(id, updates);
    if (!updated) {
      return NextResponse.json({ success: false, error: 'Student not found' }, { status: 404 });
    }

    await AuditService.logAction(
      'Xain Wolf',
      'UPDATE_STUDENT',
      'students',
      `Updated academic profile for ${updated.name} (${updated.rollNo})`
    );

    return NextResponse.json({ success: true, data: updated });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to update student' },
      { status: 400 }
    );
  }
}

export async function PATCH(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, action, amount, reason, streak, shields, title, message } = body;

    if (!id) {
      return NextResponse.json({ success: false, error: 'Student ID is required' }, { status: 400 });
    }

    let result;
    if (action === 'toggle_verification') {
      result = await StudentService.toggleVerification(id);
      await AuditService.logAction(
        'Xain Wolf',
        'TOGGLE_VERIFICATION',
        'students',
        `Toggled verification status to ${result?.isVerified} for ${result?.name}`
      );
    } else if (action === 'toggle_pro') {
      result = await StudentService.toggleProStatus(id);
      await AuditService.logAction(
        'Xain Wolf',
        'TOGGLE_PRO_STATUS',
        'students',
        `Toggled Pro VIP subscription to ${result?.isPro} for ${result?.name}`
      );
    } else if (action === 'adjust_sparks') {
      result = await StudentService.adjustSparks(id, amount || 0, reason || 'Admin grant');
      await AuditService.logAction(
        'Xain Wolf',
        'ADJUST_SPARKS',
        'store',
        `Adjusted Sparks by ${amount > 0 ? '+' : ''}${amount} for ${result?.name}. Reason: ${reason}`
      );
    } else if (action === 'adjust_streak') {
      result = await StudentService.adjustStreak(id, streak ?? 1, shields);
      await AuditService.logAction(
        'Xain Wolf',
        'ADJUST_STREAK',
        'students',
        `Adjusted Streak to ${streak}d (Shields: ${shields}) for ${result?.name}`
      );
    } else if (action === 'reset_password') {
      const student = await StudentService.getStudentById(id);
      const tempKey = `SYNCRA-PASS-${Math.floor(100000 + Math.random() * 900000)}`;
      await AuditService.logAction(
        'Xain Wolf',
        'RESET_STUDENT_PASSWORD',
        'security',
        `Generated temporary access key for ${student?.name} (${student?.rollNo})`,
        'warning'
      );
      return NextResponse.json({
        success: true,
        data: { tempKey, studentName: student?.name, email: student?.email },
      });
    } else if (action === 'send_alert') {
      const student = await StudentService.getStudentById(id);
      await AuditService.logAction(
        'Xain Wolf',
        'DIRECT_STUDENT_ALERT',
        'notifications',
        `Dispatched direct notification to ${student?.name}: "${title || 'Academic Alert'}"`
      );
      return NextResponse.json({
        success: true,
        data: { dispatched: true, recipient: student?.name, title, message },
      });
    } else {
      return NextResponse.json({ success: false, error: 'Invalid PATCH action' }, { status: 400 });
    }

    return NextResponse.json({ success: true, data: result });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to execute student action' },
      { status: 400 }
    );
  }
}

export async function DELETE(req: NextRequest) {
  try {
    const { searchParams } = new URL(req.url);
    const id = searchParams.get('id');

    if (!id) {
      return NextResponse.json({ success: false, error: 'Student ID is required' }, { status: 400 });
    }

    const student = await StudentService.getStudentById(id);
    const success = await StudentService.deleteStudent(id);

    if (success && student) {
      await AuditService.logAction(
        'Xain Wolf',
        'DELETE_STUDENT',
        'students',
        `Removed student record: ${student.name} (${student.rollNo})`,
        'warning'
      );
    }

    return NextResponse.json({ success });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to delete student' },
      { status: 500 }
    );
  }
}
