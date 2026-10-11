import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/guest_auth_prompt_sheet.dart';
import '../../../../core/widgets/info_tooltip_button.dart';
import '../../../../core/widgets/syncra_top_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../auth/presentation/screens/register_screen.dart';
import '../../domain/entities/store_item.dart';
import '../providers/store_provider.dart';
import '../widgets/payment_gateway_sheet.dart';
import '../widgets/purchase_sheet.dart';
import '../widgets/store_item_card.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _sparksPacks = [
    {
      'title': 'Pocket Sparks Pack',
      'sparks': 500,
      'price': 0.99,
      'badge': 'STARTER',
    },
    {
      'title': 'Scholar Vault Pack',
      'sparks': 2000,
      'price': 2.99,
      'badge': 'POPULAR',
    },
    {
      'title': 'Dean Edition Pack',
      'sparks': 6000,
      'price': 7.99,
      'badge': 'BEST VALUE',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storeState = ref.watch(storeControllerProvider);
    final storeNotifier = ref.read(storeControllerProvider.notifier);

    final categories = ['All', 'Boosters', 'Themes', 'Badges', 'Perks', 'Saved'];
    final isVip = storeState.isVipUnlocked;

    final bgColor = isDark ? MatchaColors.obsidian : MatchaColors.lightBg;
    final cardBg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    // Filter items by category and search
    final items = storeState.filteredItems.where((item) {
      if (_searchQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. Unified Global Top Bar
              const SyncraTopBar(
                customTitle: 'Store',
                customSubtitle: 'Rewards Vault',
              ),
              const SizedBox(height: 16),

              // 1. Header with Info Tooltip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sparks Store',
                        style: GoogleFonts.lexend(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Redeem academic boosts & gear',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const InfoTooltipButton(
                    title: 'Sparks Rewards Economy',
                    description:
                        'Sparks are reward points earned through disciplined academic study and habit consistency.',
                    bulletPoints: [
                      '+25 Sparks per 25-minute Pomodoro focus session',
                      '+50 Sparks per 50-minute Deep Work sprint',
                      '+15 Sparks for each completed daily habit',
                      'Redeem Sparks for streak shields, boosters, avatar gear, and custom themes',
                    ],
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (ref.watch(authControllerProvider) is Authenticated &&
                  (ref.watch(authControllerProvider) as Authenticated).user.isGuest) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MatchaColors.matchaPrimary.withAlpha(isDark ? 35 : 20),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MatchaColors.matchaPrimary.withAlpha(90)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MatchaColors.matchaPrimary.withAlpha(50),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shopping_bag_outlined, color: MatchaColors.matchaDeep, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Guest Account Notice',
                              style: GoogleFonts.lexend(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Register to keep purchased items, streak shields, and saved power-ups permanently.',
                              style: GoogleFonts.lexend(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? MatchaColors.darkMatchaPrimary : MatchaColors.matchaPrimary,
                          foregroundColor: const Color(0xFF151C16),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Register', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],

              // 2. Hero Sparks Balance Card
              _buildHeroSparksCard(context, isDark, storeState.sparksBalance),
              const SizedBox(height: 16),

              // 3. Syncra Pro VIP Academic Pass Card
              _buildVipSubscriptionCard(context, isDark, isVip),
              const SizedBox(height: 16),

              // 4. In-App Sparks Top-Up Bundles
              Text(
                'Top-Up Sparks Vault',
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 10),

              Row(
                children: _sparksPacks.map((pack) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: borderCol),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                                  : MatchaColors.matchaSubtle,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              pack['badge'] as String,
                              style: GoogleFonts.lexend(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? MatchaColors.darkMatchaAccent
                                    : MatchaColors.matchaDeep,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 16,
                                color: Color(0xFFD97706),
                              ),
                              Text(
                                '${pack['sparks']}',
                                style: GoogleFonts.lexend(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 32,
                            child: ElevatedButton(
                              onPressed: () {
                                final authState = ref.read(authControllerProvider);
                                if (authState is Authenticated && authState.user.isGuest) {
                                  GuestAuthPromptSheet.show(
                                    context,
                                    featureName: 'Sparks Coin Vault',
                                    featureDescription: 'Acquire academic reward coins to unlock exclusive boosters and streak shields.',
                                  );
                                  return;
                                }
                                PaymentGatewaySheet.show(
                                  context,
                                  productName: pack['title'] as String,
                                  productType: 'sparks_pack',
                                  sparksAmount: pack['sparks'] as int,
                                  priceUsd: (pack['price'] as num).toDouble(),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDark
                                    ? MatchaColors.darkMatchaPrimary
                                    : MatchaColors.matchaDeep,
                                foregroundColor: isDark
                                    ? MatchaColors.obsidian
                                    : Colors.white,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                '\$${pack['price']}',
                                style: GoogleFonts.lexend(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // 5. Search & Category Filters
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: GoogleFonts.lexend(color: textPrimary),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search boosters, themes, badges...',
                    hintStyle: GoogleFonts.lexend(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: textSecondary,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: categories.map((cat) {
                    final isSelected = storeState.activeCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          cat,
                          style: GoogleFonts.lexend(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? (isDark
                                    ? MatchaColors.obsidian
                                    : Colors.white)
                                : textSecondary,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            HapticFeedback.selectionClick();
                            storeNotifier.setCategory(cat);
                          }
                        },
                        selectedColor: isDark
                            ? MatchaColors.darkMatchaPrimary
                            : MatchaColors.pillDark,
                        backgroundColor: cardBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : borderCol,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // 7. Catalog Items Grid / List
              if (items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  child: Text(
                    'No store items match your search.',
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                  ),
                )
              else
                ...items.map(
                  (item) => StoreItemCard(
                    item: item,
                    onPurchase: () {
                      _handlePurchase(
                        context,
                        item,
                        storeState.sparksBalance,
                        storeNotifier,
                        isDark,
                      );
                    },
                    onEquip: () {
                      storeNotifier.equipTheme(item.id);
                    },
                  ),
                ),

              // Bottom Padding for Floating Navbar
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSparksCard(
      BuildContext context, bool isDark, int sparksBalance) {
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF222B25),
                  const Color(0xFF1B231D),
                ]
              : [
                  const Color(0xFFF0F7E6),
                  const Color(0xFFE2EED0),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? MatchaColors.darkBorder
              : const Color(0xFFD3E7B7),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'YOUR SPARKS VAULT',
                style: GoogleFonts.lexend(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: isDark
                      ? MatchaColors.darkMatchaAccent
                      : MatchaColors.matchaDeep,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97706).withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'SYNCRA WALLET',
                  style: GoogleFonts.lexend(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Icon(
                Icons.bolt_rounded,
                size: 28,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 4),
              Text(
                '$sparksBalance',
                style: GoogleFonts.lexend(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.0,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Sparks',
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Complete study sprints and habits to accumulate sparks naturally',
            style: GoogleFonts.lexend(
              fontSize: 11.5,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVipSubscriptionCard(
      BuildContext context, bool isDark, bool isVip) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [
                  const Color(0xFF2A2338),
                  const Color(0xFF1E182A),
                ]
              : [
                  const Color(0xFFEDE7F6),
                  const Color(0xFFD1C4E9),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF7E57C2).withAlpha(100),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFF7E57C2),
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Syncra Pro VIP Pass',
                    style: GoogleFonts.lexend(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF311B92),
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isVip
                      ? Colors.green.withAlpha(40)
                      : const Color(0xFF7E57C2).withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isVip ? 'UNLOCKED' : '\$4.99 / MO',
                  style: GoogleFonts.lexend(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isVip
                        ? Colors.greenAccent
                        : (isDark ? Colors.white : const Color(0xFF512DA8)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Unlock unlimited Neural AI Schedule & Doc Parsing, Spotify Study Audio link, and infinite streak shields.',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          if (!isVip)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final authState = ref.read(authControllerProvider);
                  if (authState is Authenticated && authState.user.isGuest) {
                    GuestAuthPromptSheet.show(
                      context,
                      featureName: 'Syncra Pro VIP Pass',
                      featureDescription: 'Unlock unlimited neural document processing, priority AI servers, and exclusive avatar themes.',
                    );
                    return;
                  }
                  PaymentGatewaySheet.show(
                    context,
                    productName: 'Syncra Pro VIP Academic Pass',
                    productType: 'vip_sub',
                    priceUsd: 4.99,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E57C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  alignment: Alignment.center,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Upgrade to Pro VIP',
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handlePurchase(
    BuildContext context,
    StoreItem item,
    int currentBalance,
    StoreController storeNotifier,
    bool isDark,
  ) async {
    final authState = ref.read(authControllerProvider);
    if (authState is Authenticated && authState.user.isGuest) {
      GuestAuthPromptSheet.show(
        context,
        featureName: 'Store Purchases',
        featureDescription: 'Unlock avatar accessories, streak shield protections, and luxury academic themes.',
      );
      return;
    }
    await PurchaseConfirmationSheet.show(
      context,
      item: item,
      currentBalance: currentBalance,
      onConfirm: () {
        final success = storeNotifier.purchaseItem(item.id);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unlocked ${item.title}!',
                style: GoogleFonts.lexend(fontWeight: FontWeight.w600),
              ),
              backgroundColor: isDark
                  ? MatchaColors.darkMatchaPrimary
                  : MatchaColors.matchaDeep,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
    );
  }
}
