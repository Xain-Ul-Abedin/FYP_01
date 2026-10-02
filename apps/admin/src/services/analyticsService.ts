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
    fifoLatencyMs: number;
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
    return {
      totalStudents: 1420,
      verifiedStudents: 1285,
      activeStreaks: 984,
      streakHealthPercentage: 89.4,
      totalStudyHours: 4280.5,
      sparksInCirculation: 184500,
      activeSquadsCount: 48,
      activeInstitutionsCount: 6,
      systemHealth: {
        status: 'OPERATIONAL',
        fifoLatencyMs: 1.8,
        dbStatus: 'CONNECTED',
        uptimeHours: 342,
      },
      weeklyVelocityChart: [
        { day: 'Mon', hours: 620.5, sessions: 840 },
        { day: 'Tue', hours: 710.2, sessions: 960 },
        { day: 'Wed', hours: 590.0, sessions: 790 },
        { day: 'Thu', hours: 820.4, sessions: 1100 },
        { day: 'Fri', hours: 680.1, sessions: 910 },
        { day: 'Sat', hours: 430.8, sessions: 540 },
        { day: 'Sun', hours: 428.5, sessions: 560 },
      ],
      categoryBreakdown: [
        { category: 'Computer Systems & OS', percentage: 35, count: 498 },
        { category: 'Algorithms & Data Structures', percentage: 25, count: 355 },
        { category: 'Linear Algebra & Stats', percentage: 20, count: 284 },
        { category: 'Mobile & Web Engineering', percentage: 15, count: 213 },
        { category: 'Ethics & Research', percentage: 5, count: 70 },
      ],
      recentOtpChallenges: [
        { email: '24-st-038@students.ptut.edu.pk', code: '849201', expiresInSeconds: 284, isUsed: false },
        { email: 'alex.mercer@fast.edu.pk', code: '519302', expiresInSeconds: 140, isUsed: false },
        { email: 'sarah.khan@nust.edu.pk', code: '918234', expiresInSeconds: 52, isUsed: true },
      ],
      recentActivity: [
        { id: 'act-1', actor: 'Alex Mercer (FAST-NUCES)', action: 'Completed 50m Deep Work sprint', timeAgo: '2m ago', type: 'student' },
        { id: 'act-2', actor: 'Zain Ul Abedin (PTUT)', action: 'Equipped Matcha Varsity Jacket', timeAgo: '6m ago', type: 'store' },
        { id: 'act-3', actor: 'Binary Beasts Squad', action: 'Reached #1 on Weekly Leaderboard', timeAgo: '14m ago', type: 'squad' },
        { id: 'act-4', actor: 'System Telemetry', action: 'Daily streak preservation job executed [PASS]', timeAgo: '32m ago', type: 'system' },
      ],
    };
  }
}
