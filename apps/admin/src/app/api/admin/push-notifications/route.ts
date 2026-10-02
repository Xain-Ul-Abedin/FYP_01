import { NextRequest, NextResponse } from 'next/server';
import { AuditService } from '@/services/auditService';

export interface PushNotificationDTO {
  id: string;
  title: string;
  body: string;
  type: 'streak_warning' | 'habit_reminder' | 'class_alert' | 'squad_notice' | 'broadcast';
  targetAudience: 'all' | 'specific_university' | 'specific_student';
  targetValue?: string;
  dispatchedBy: string;
  timestamp: string;
  status: 'dispatched' | 'scheduled';
}

let notificationQueue: PushNotificationDTO[] = [
  {
    id: 'pn_001',
    title: 'Streak Freeze Alert',
    body: 'Your 14-day study streak is about to break in 2 hours! Complete your daily sprint or activate a shield.',
    type: 'streak_warning',
    targetAudience: 'all',
    dispatchedBy: 'SuperAdmin (Siesta)',
    timestamp: '2026-10-02 21:00:00',
    status: 'dispatched',
  },
  {
    id: 'pn_002',
    title: 'Class Starting: Distributed Systems',
    body: 'Room CS-302 in 15 minutes. Prepare your lecture notes.',
    type: 'class_alert',
    targetAudience: 'specific_university',
    targetValue: 'PTUT',
    dispatchedBy: 'Timetable Automation',
    timestamp: '2026-10-02 08:45:00',
    status: 'dispatched',
  },
];

export async function GET(req: NextRequest) {
  try {
    return NextResponse.json({
      success: true,
      count: notificationQueue.length,
      data: notificationQueue,
    });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to fetch notifications' },
      { status: 500 }
    );
  }
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { title, body: notifBody, type, targetAudience, targetValue } = body;

    if (!title || !notifBody) {
      return NextResponse.json(
        { success: false, error: 'Title and body are required' },
        { status: 400 }
      );
    }

    const newNotification: PushNotificationDTO = {
      id: `pn_${Date.now()}`,
      title,
      body: notifBody,
      type: type || 'broadcast',
      targetAudience: targetAudience || 'all',
      targetValue,
      dispatchedBy: 'SuperAdmin (Siesta)',
      timestamp: new Date().toISOString().replace('T', ' ').substring(0, 19),
      status: 'dispatched',
    };

    notificationQueue.unshift(newNotification);

    await AuditService.logAction(
      'SuperAdmin (Siesta)',
      'DISPATCH_PUSH_NOTIFICATION',
      'system',
      `Dispatched [${newNotification.type.toUpperCase()}] push notification: "${title}" to target: ${targetAudience}`
    );

    return NextResponse.json({ success: true, data: newNotification }, { status: 201 });
  } catch (error: any) {
    return NextResponse.json(
      { success: false, error: error.message || 'Failed to dispatch push notification' },
      { status: 400 }
    );
  }
}
