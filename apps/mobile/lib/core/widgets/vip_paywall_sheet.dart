import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../../features/store/presentation/widgets/payment_gateway_sheet.dart';

class VipPaywallSheet extends ConsumerWidget {
  final String featureName;
  final String featureDescription;

  const VipPaywallSheet({
    super.key,
    required this.featureName,
    required this.featureDescription,
  });

  static Future<void> show(
    BuildContext context, {
    required String featureName,
    required String featureDescription,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VipPaywallSheet(
        featureName: featureName,
        featureDescription: featureDescription,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary = isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary = isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Crown Icon Hero
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B).withOpacity(0.18),
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
              ),
              child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 32),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Unlock Syncra Pro VIP',
            textAlign: TextAlign.center,
            style: AppTypography.bubbleHeading(
              fontSize: 22,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'You have used your 1 free sample trial for $featureName. Upgrade to Pro VIP to unlock unlimited neural document processing and AI tools.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(fontSize: 12, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),

          // Features List
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF161C18) : const Color(0xFFF7FAF4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                _buildPerkRow('Unlimited Neural Doc-to-Todo Parsing', isDark),
                const SizedBox(height: 10),
                _buildPerkRow('Automated PDF Timetable Schedule Extraction', isDark),
                const SizedBox(height: 10),
                _buildPerkRow('Syncra AI Study Assistant & Quiz Master', isDark),
                const SizedBox(height: 10),
                _buildPerkRow('Exclusive 3D Glass Bubble VIP Avatars', isDark),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Price & Upgrade Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: const Color(0xFF151C16),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(context);
              final success = await PaymentGatewaySheet.show(
                context,
                productName: 'Syncra Pro VIP Membership',
                productType: 'vip_sub',
                sparksAmount: 1200,
                priceUsd: 4.99,
              );
              if (success == true && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Syncra Pro VIP Activated!'),
                    backgroundColor: MatchaColors.matchaPrimary,
                  ),
                );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Upgrade to Pro VIP • \$4.99/mo',
                  style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Maybe Later',
              style: GoogleFonts.lexend(color: textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerkRow(String text, bool isDark) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: MatchaColors.matchaPrimary, size: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.lexend(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
