import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { Habit } from '@/models/Habit';
import { StudentService } from '@/services/studentService';

export const dynamic = 'force-dynamic';

export async function GET(req: NextRequest) {
  try {
    const studentId = req.nextUrl.searchParams.get('studentId');
    let student = studentId ? await StudentService.getStudentById(studentId) : null;
    if (!student) {
      student = await StudentService.getPrimaryStudent();
    }

    let habits: any[] = [];
    try {
      await connectToDatabase();
      habits = await Habit.find().sort({ createdAt: -1 }).limit(10).lean();
    } catch {
      // Fallback
    }

    const formattedHabits = habits.map((h: any) => ({
      id: h._id ? h._id.toString() : h.id,
      title: h.title,
      category: h.category,
      targetDurationMinutes: h.targetDurationMinutes || 25,
      isCompleted: Boolean(h.isCompleted),
      streakCount: h.streakCount || 0,
      lastCompletedDate: h.lastCompletedDate ? new Date(h.lastCompletedDate).toISOString() : null,
    }));

    const completedCount = formattedHabits.filter((h) => h.isCompleted).length;
    const totalCount = formattedHabits.length;
    const dailyGoalPercentage = totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0;

    const academicModules = [
      {
        id: 'mod-coursework',
        title: 'Coursework Sprints',
        subtitle: 'Finals Prep & Milestones',
        countText: '3 Active Sprints',
        category: 'Assignments',
        badgeText: 'Due in 4 Days',
        accentColorHex: '#FFE4DE',
        iconKey: 'assignment',
      },
      {
        id: 'mod-timetable',
        title: 'Timetable Radar',
        subtitle: 'Lab 4 • CS Department',
        countText: 'Next: 02:00 PM',
        category: 'Schedule',
        badgeText: 'Live Room 302',
        accentColorHex: '#E3F2FD',
        iconKey: 'schedule',
      },
      {
        id: 'mod-velocity',
        title: 'Daily Velocity',
        subtitle: `${student.currentStreak} Day Streak Active`,
        countText: '84% Momentum',
        category: 'Habits',
        badgeText: 'Top 5% Cohort',
        accentColorHex: '#E8F5E9',
        iconKey: 'velocity',
      },
      {
        id: 'mod-squads',
        title: 'Study Squads',
        subtitle: 'Software Eng. Batch 2024',
        countText: '4 Peers Online',
        category: 'Social',
        badgeText: 'Active Room',
        accentColorHex: '#F3E5F5',
        iconKey: 'group',
      },
    ];

    return NextResponse.json({
      success: true,
      data: {
        studentId: student.id,
        studentName: student.name,
        email: student.email,
        rollNo: student.rollNo,
        university: student.university,
        major: student.major,
        academicYear: student.academicYear,
        gender: student.gender,
        phoneNumber: student.phoneNumber,
        dob: student.dob,
        avatarMode: student.avatarMode,
        selectedPfp: student.selectedPfp,
        avatarConfig: student.avatarConfig,
        unlockedPfps: student.unlockedPfps,
        inventory: student.inventory,
        sparksBalance: student.sparksBalance,
        currentStreak: student.currentStreak,
        streakShields: student.streakShields,
        longestStreak: student.longestStreak,
        isPro: student.isPro,
        isVerified: student.isVerified,
        dailyGoalPercentage,
        completedHabitsCount: completedCount,
        totalHabitsCount: totalCount,
        weekDayStatuses: [true, true, true, true, true, false, false],
        habits: formattedHabits,
        academicModules,
        heroSprintTitle: 'Coursework Sprint: Finals Prep',
        heroSprintSubtitle: '3 milestones due in 4 days • Sync with Squad',
      },
    });
  } catch (error: any) {
    console.error('Failed to get student summary:', error);
    return NextResponse.json(
      {
        success: false,
        error: error.message || 'Internal server error',
      },
      { status: 500 }
    );
  }
}
