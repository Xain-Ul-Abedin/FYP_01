import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/colors.dart';
import '../providers/store_provider.dart';

class PaymentGatewaySheet extends ConsumerStatefulWidget {
  final String productName;
  final String productType; // 'sparks_pack' or 'vip_sub'
  final int sparksAmount;
  final double priceUsd;

  const PaymentGatewaySheet({
    super.key,
    required this.productName,
    required this.productType,
    this.sparksAmount = 0,
    required this.priceUsd,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String productName,
    required String productType,
    int sparksAmount = 0,
    required double priceUsd,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: PaymentGatewaySheet(
          productName: productName,
          productType: productType,
          sparksAmount: sparksAmount,
          priceUsd: priceUsd,
        ),
      ),
    );
  }

  @override
  ConsumerState<PaymentGatewaySheet> createState() =>
      _PaymentGatewaySheetState();
}

class _PaymentGatewaySheetState extends ConsumerState<PaymentGatewaySheet> {
  int _selectedPaymentMethod = 0; // 0: Card, 1: Google Pay, 2: Student Wallet (EasyPaisa/JazzCash)
  bool _isProcessing = false;

  final TextEditingController _cardNumberCtrl =
      TextEditingController(text: '4242 •••• •••• 4242');
  final TextEditingController _expiryCtrl =
      TextEditingController(text: '12/28');
  final TextEditingController _cvvCtrl = TextEditingController(text: '884');
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Alex Mercer');
  final TextEditingController _walletPhoneCtrl =
      TextEditingController(text: '03001234567');

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _nameCtrl.dispose();
    _walletPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;

    // Fulfill order
    if (widget.productType == 'vip_sub') {
      ref.read(storeControllerProvider.notifier).unlockVip();
    } else if (widget.sparksAmount > 0) {
      ref.read(storeControllerProvider.notifier).creditSparks(widget.sparksAmount);
    }

    setState(() => _isProcessing = false);
    HapticFeedback.heavyImpact();

    Navigator.of(context).pop(true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Payment Successful! ${widget.productName} has been activated.',
          style: GoogleFonts.lexend(),
        ),
        backgroundColor: MatchaColors.matchaDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? MatchaColors.surfaceCharcoal : Colors.white;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;
    final textSecondary =
        isDark ? MatchaColors.darkTextSecondary : MatchaColors.lightTextSecondary;
    final borderCol =
        isDark ? MatchaColors.darkBorder : MatchaColors.lightBorder;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle Bar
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

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checkout & Payment',
                      style: GoogleFonts.lexend(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '256-Bit SSL Encrypted Gateway',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MatchaColors.darkMatchaPrimary.withAlpha(40)
                        : MatchaColors.matchaSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '\$${widget.priceUsd.toStringAsFixed(2)}',
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? MatchaColors.darkMatchaAccent
                          : MatchaColors.matchaDeep,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Product Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? MatchaColors.obsidian
                    : MatchaColors.lightBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary.withAlpha(50)
                          : MatchaColors.matchaSubtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.productType == 'vip_sub'
                          ? Icons.verified_rounded
                          : Icons.bolt_rounded,
                      color: isDark
                          ? MatchaColors.darkMatchaPrimary
                          : MatchaColors.matchaDeep,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.productName,
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          widget.productType == 'vip_sub'
                              ? 'Monthly Recurring Academic Pass'
                              : '+${widget.sparksAmount} Vault Sparks Instant Credit',
                          style: GoogleFonts.lexend(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Payment Method Selector
            Text(
              'Select Payment Method',
              style: GoogleFonts.lexend(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                _buildMethodTile(
                  index: 0,
                  icon: Icons.credit_card_rounded,
                  title: 'Credit Card',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildMethodTile(
                  index: 1,
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Google Pay',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildMethodTile(
                  index: 2,
                  icon: Icons.phone_android_rounded,
                  title: 'Student Wallet',
                  isDark: isDark,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Method Fields Form
            if (_selectedPaymentMethod == 0) ...[
              // Card Details
              TextFormField(
                controller: _cardNumberCtrl,
                style: GoogleFonts.lexend(color: textPrimary),
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryCtrl,
                      style: GoogleFonts.lexend(color: textPrimary),
                      decoration: InputDecoration(
                        labelText: 'MM / YY',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _cvvCtrl,
                      style: GoogleFonts.lexend(color: textPrimary),
                      decoration: InputDecoration(
                        labelText: 'CVV / CVC',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (_selectedPaymentMethod == 1) ...[
              // Google Pay
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? MatchaColors.obsidian : MatchaColors.lightBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderCol),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Google Pay account synced (alex.mercer@gmail.com)',
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Student Wallet (EasyPaisa / JazzCash / SadaPay / Raast)
              TextFormField(
                controller: _walletPhoneCtrl,
                keyboardType: TextInputType.phone,
                style: GoogleFonts.lexend(color: textPrimary),
                decoration: InputDecoration(
                  labelText: 'EasyPaisa / JazzCash / SadaPay Mobile No',
                  prefixIcon: const Icon(Icons.phone_android_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 22),

            // Pay Action Button
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep,
                  foregroundColor:
                      isDark ? MatchaColors.obsidian : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_outline_rounded, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Pay \$${widget.priceUsd.toStringAsFixed(2)} Now',
                            style: GoogleFonts.lexend(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodTile({
    required int index,
    required IconData icon,
    required String title,
    required bool isDark,
  }) {
    final isSelected = _selectedPaymentMethod == index;
    final textPrimary =
        isDark ? MatchaColors.darkTextPrimary : MatchaColors.lightTextPrimary;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedPaymentMethod = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                    ? MatchaColors.darkMatchaPrimary.withAlpha(30)
                    : MatchaColors.matchaSubtle)
                : (isDark ? MatchaColors.obsidian : MatchaColors.lightBg),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? (isDark
                      ? MatchaColors.darkMatchaPrimary
                      : MatchaColors.matchaDeep)
                  : (isDark
                      ? MatchaColors.darkBorder
                      : MatchaColors.lightBorder),
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected
                    ? (isDark
                        ? MatchaColors.darkMatchaPrimary
                        : MatchaColors.matchaDeep)
                    : textPrimary.withAlpha(160),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
