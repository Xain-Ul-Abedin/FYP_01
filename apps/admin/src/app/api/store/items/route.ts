import { NextResponse } from 'next/server';
import { connectToDatabase } from '@/lib/db';
import { StoreItem } from '@/models/StoreItem';

export const dynamic = 'force-dynamic';

export async function GET() {
  try {
    await connectToDatabase();
    const items = await StoreItem.find({ isAvailable: true }).sort({
      sparksCost: 1,
    });

    if (!items || items.length === 0) {
      // Default initial store items
      const defaultItems = [
        {
          id: 'streak_shield',
          title: 'Streak Freeze Shield',
          subtitle: '48-hour grace protection',
          category: 'boosters',
          sparksCost: 50,
          iconType: 'shield',
          description:
              'Protects your continuous daily streak from resetting if you miss a study or habit session.',
          perks: [
            'Automatic activation upon day lapse',
            'Stack up to 3 active shields',
            'Valid across all active habits',
          ],
          isAvailable: true,
        },
        {
          id: 'double_xp_elixir',
          title: 'Double XP Elixir',
          subtitle: '2x XP for 24 hours',
          category: 'boosters',
          sparksCost: 80,
          iconType: 'bolt',
          description:
              'Doubles all XP earned from completed Pomodoro and Deep Work focus sessions for 24 hours.',
          perks: [
            'Applies to 25m and 50m sessions',
            'Accelerates student level progression',
            'Immediate activation',
          ],
          isAvailable: true,
        },
        {
          id: 'theme_sage_noir',
          title: 'Matcha Sage Noir',
          subtitle: 'Premium olive-sage dark palette',
          category: 'themes',
          sparksCost: 120,
          iconType: 'palette',
          description:
              'Unlocks a custom calibrated botanical olive-sage dark mode palette designed for nighttime study comfort.',
          perks: [
            'OLED-optimized contrast',
            'Calibrated soothing accent tones',
            'Permanent account unlock',
          ],
          isAvailable: true,
        },
        {
          id: 'theme_sakura_matcha',
          title: 'Sakura Blossom Matcha',
          subtitle: 'Pastel blush accents',
          category: 'themes',
          sparksCost: 150,
          iconType: 'brush',
          description:
              'Unlocks the Sakura spring edition with subtle pastel petal badges and custom card outlines.',
          perks: [
            'Pastel badge system',
            'Custom light and dark variations',
            'Permanent account unlock',
          ],
          isAvailable: true,
        },
        {
          id: 'badge_dean_list',
          title: "Dean's Velocity Badge",
          subtitle: '14-day sprint distinction',
          category: 'badges',
          sparksCost: 100,
          iconType: 'military_tech',
          description:
              'A prestigious digital crest displayed on your student profile and study squads leaderboard.',
          perks: [
            'Verified student honor badge',
            'Squad leaderboard highlight',
            'Permanent profile trophy',
          ],
          isAvailable: true,
        },
        {
          id: 'badge_code_architect',
          title: 'Code Architect Crest',
          subtitle: 'Software sprint honor',
          category: 'badges',
          sparksCost: 90,
          iconType: 'code',
          description:
              'Showcases your dedication to daily programming sprints and algorithmic practice.',
          perks: [
            'Coding habit badge',
            'Profile showcase slot',
            'Permanent unlock',
          ],
          isAvailable: true,
        },
        {
          id: 'cafe_voucher',
          title: 'Campus Brew Pass',
          subtitle: 'University cafe perk',
          category: 'perks',
          sparksCost: 250,
          iconType: 'local_cafe',
          description:
              'Redeemable digital coupon for a free beverage at participating university campus cafes.',
          perks: [
            'Redeemable via student QR scan',
            'Sponsored university partner perk',
            'Single-use reward voucher',
          ],
          isAvailable: true,
        },
      ];

      return NextResponse.json({
        success: true,
        data: defaultItems,
      });
    }

    return NextResponse.json({
      success: true,
      data: items,
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        success: false,
        message: 'Failed to retrieve store catalog',
        error: error.message,
      },
      { status: 500 }
    );
  }
}
