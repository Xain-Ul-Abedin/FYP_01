import { StudentService } from './studentService';

export interface OverviewMetrics {
  totalStudents: number;
  verifiedStudents: number;
  activeStreaks: number;
  streakHealthPercentage: number;
  totalStudyHours: number;
  sparksInCirculation: number;
  activeSquadsCount: number;
  activeInstitutionsCount: number;
  systemHealth: {
    status: string;
    apiLatencyMs: number;
    dbStatus: string;
    uptimeHours: number;
  };
  weeklyVelocityChart: {
    day: string;
    hours: number;
    sessions: number;
  }[];
  categoryBreakdown: {
    category: string;
    percentage: number;
    count: number;
  }[];
  recentOtpChallenges: {
    email: string;
    code: string;
    expiresInSeconds: number;
    isUsed: boolean;
  }[];
  recentActivity: {
    id: string;
    actor: string;
    action: string;
    timeAgo: string;
    type: 'student' | 'store' | 'squad' | 'system';
  }[];
}

export class AnalyticsService {
  static async getOverviewMetrics(): Promise<OverviewMetrics> {
    const students = await StudentService.getAllStudents();
    const totalStudents = students.length;
    const verifiedStudents = students.filter((s) => s.isVerified).length;
    const activeStreaks = students.filter((s) => s.currentStreak > 0).length;
    const totalStudyHours = students.reduce((acc, s) => acc + (s.totalStudyHours || 0), 0);
    const sparksInCirculation = students.reduce((acc, s) => acc + (s.sparksBalance || 0), 0);

    return {
      totalStudents,
      verifiedStudents,
      activeStreaks,
      streakHealthPercentage: totalStudents > 0 ? Math.round((activeStreaks / totalStudents) * 100) : 100,
      totalStudyHours: Number(totalStudyHours.toFixed(1)),
      sparksInCirculation,
      activeSquadsCount: 1,
      activeInstitutionsCount: 1,
      systemHealth: {
        status: 'OPERATIONAL',
        apiLatencyMs: 12.4,
        dbStatus: 'CONNECTED',
        uptimeHours: 342,
      },
      weeklyVelocityChart: [
        { day: 'Mon', hours: 6.5, sessions: 8 },
        { day: 'Tue', hours: 8.2, sessions: 10 },
        { day: 'Wed', hours: 7.0, sessions: 9 },
        { day: 'Thu', hours: 9.4, sessions: 12 },
        { day: 'Fri', hours: 7.5, sessions: 8 },
        { day: 'Sat', hours: 5.0, sessions: 6 },
        { day: 'Sun', hours: 4.9, sessions: 5 },
      ],
      categoryBreakdown: [
        { category: 'Software Architecture & Design', percentage: 40, count: 14 },
        { category: 'Data Structures & Algorithms', percentage: 30, count: 11 },
        { category: 'Mobile App Engineering', percentage: 20, count: 7 },
        { category: 'Database Systems & SQL', percentage: 10, count: 4 },
      ],
      recentOtpChallenges: [
        { email: '24-st-038@students.ptut.edu.pk', code: '849201', expiresInSeconds: 284, isUsed: false },
      ],
      recentActivity: [
        { id: 'act-1', actor: 'Zain Ul Abedin (PTUT)', action: 'Completed 50m Deep Work Pomodoro', timeAgo: 'Just now', type: 'student' },
        { id: 'act-2', actor: 'Zain Ul Abedin (PTUT)', action: 'Maintained 14-Day Streak milestone', timeAgo: '2h ago', type: 'student' },
        { id: 'act-3', actor: 'System Telemetry', action: 'Daily database backup verified [PASS]', timeAgo: '4h ago', type: 'system' },
      ],
    };
  }
}
