import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { FocusSession } from '@/models/FocusSession';
import { StudentService } from '@/services/studentService';

export const dynamic = 'force-dynamic';

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { sessionType = 'pomodoro', durationMinutes = 25, notes = '', studentId } = body;

    const duration = Number(durationMinutes) || 25;
    const sparksEarned = duration >= 50 ? 50 : 25;
    const xpEarned = duration >= 50 ? 100 : 50;

    let targetStudent = studentId ? await StudentService.getStudentById(studentId) : null;
    if (!targetStudent) {
      targetStudent = await StudentService.getPrimaryStudent();
    }

    if (targetStudent) {
      await StudentService.adjustSparks(targetStudent.id, sparksEarned, `Completed ${duration}m focus session`);
      await StudentService.updateStudent(targetStudent.id, {
        totalStudyHours: targetStudent.totalStudyHours + (duration / 60),
        completedTasksCount: targetStudent.completedTasksCount + 1,
      });
    }

    let sessionId = `fs_${Date.now()}`;
    try {
      await connectToDatabase();
      const session = await FocusSession.create({
        sessionType,
        durationMinutes: duration,
        sparksEarned,
        xpEarned,
        notes,
        completedAt: new Date(),
      });
      sessionId = session._id.toString();
    } catch {
      // Memory fallback
    }

    const updatedStudent = targetStudent ? await StudentService.getStudentById(targetStudent.id) : null;

    return NextResponse.json(
      {
        success: true,
        message: `Focus session logged! +${sparksEarned} Sparks earned.`,
        data: {
          id: sessionId,
          sessionType,
          durationMinutes: duration,
          sparksEarned,
          xpEarned,
          student: updatedStudent,
          completedAt: new Date().toISOString(),
        },
      },
      { status: 201 }
    );
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Internal server error' },
      { status: 500 }
    );
  }
}
