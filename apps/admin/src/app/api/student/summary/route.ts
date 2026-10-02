import { NextRequest, NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { Habit } from '@/models/Habit';
import { StudentProfile } from '@/models/StudentProfile';
import { verifyToken } from '@/lib/auth';

export const dynamic = 'force-dynamic';

export async function GET(req: NextRequest) {
  try {
    await connectToDatabase();

    const authHeader = req.headers.get('authorization');
    let studentName = 'Zain Ul Abedin';
    let rollNo = 'PTUT-F21-BSE-042';
    let university = 'Punjab Tianjin University of Technology';
    let sparksBalance = 350;
    let currentStreak = 7;
    let streakShields = 2;

    if (authHeader && authHeader.startsWith('Bearer ')) {
      const token = authHeader.split(' ')[1];
      const payload = verifyToken(token);
      if (payload && payload.studentProfileId) {
        const profile = await StudentProfile.findById(payload.studentProfileId);
        if (profile) {
          studentName = profile.name;
          rollNo = profile.rollNo;
          university = profile.university;
          sparksBalance = profile.sparksBalance || 350;
          currentStreak = profile.currentStreak || 7;
        }
      }
    }

    let habits = await Habit.find().sort({ createdAt: -1 }).limit(10).lean();

    if (!habits || habits.length === 0) {
      // Seed default sprint habits if none exist
      const defaultHabits = [
        {
          title: 'Algorithms: Dynamic Programming Set',
          category: 'Study',
          targetDurationMinutes: 45,
          isCompleted: true,
          streakCount: 5,
        },
        {
          title: 'Software Architecture Blueprint Review',
          category: 'Revision',
          targetDurationMinutes: 30,
          isCompleted: true,
          streakCount: 3,
        },
        {
          title: 'Database Normalization Sprint',
          category: 'Assignment',
          targetDurationMinutes: 25,
          isCompleted: true,
          streakCount: 7,
        },
        {
          title: 'Deep Focus Coding Sprint',
          category: 'Coding',
          targetDurationMinutes: 60,
          isCompleted: false,
          streakCount: 4,
        },
      ];
      await Habit.insertMany(defaultHabits);
      habits = await Habit.find().sort({ createdAt: -1 }).limit(10).lean();
    }

    const formattedHabits = habits.map((h: any) => ({
      id: h._id.toString(),
      title: h.title,
      category: h.category,
      targetDurationMinutes: h.targetDurationMinutes || 25,
      isCompleted: Boolean(h.isCompleted),
      streakCount: h.streakCount || 0,
      lastCompletedDate: h.lastCompletedDate ? h.lastCompletedDate.toISOString() : null,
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
        subtitle: '7 Day Streak Active',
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
        studentName,
        rollNo,
        university,
        sparksBalance,
        currentStreak,
        streakShields,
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
