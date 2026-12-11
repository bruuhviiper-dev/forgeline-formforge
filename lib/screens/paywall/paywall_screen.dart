import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  static const _benefits = [
    (LucideIcons.infinity,  'Unlimited form fills'),
    (LucideIcons.penLine,   'Unlimited signatures'),
    (LucideIcons.zap,       'Priority processing'),
    (LucideIcons.shieldCheck, 'Offline entitlement'),
  ];

  @override
  Widget build(BuildContext context) {
    final ps = context.watch<PurchaseService>();
    final appState = context.watch<AppState>();

    if (appState.isPro) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/home'));
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => context.pop(),
        ),
        title: const Text('FormForge Pro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(LucideIcons.fileCheck, size: 56, color: AppColors.accent),
            ),
            const SizedBox(height: 24),
            Text('Go Pro', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Fill unlimited PDF forms with signatures, completely offline.',
              style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ..._benefits.map((b) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(b.$1, size: 20, color: AppColors.accent),
                const SizedBox(width: 12),
                Text(b.$2, style: GoogleFonts.inter(fontSize: 15)),
              ]),
            )),
            const SizedBox(height: 32),
            if (ps.loading)
              const Center(child: CircularProgressIndicator())
            else if (ps.proPlan != null) ...[
              FilledButton(
                onPressed: ps.buyPro,
                child: Text('Start Free Trial · ${ps.proPlan!.price}/year after', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
              ),
              if (ps.lifetimePlan != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: ps.buyLifetime,
                  child: Text('Lifetime · ${ps.lifetimePlan!.price}', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                ),
              ],
            ] else ...[
              FilledButton(onPressed: null, child: const Text('Loading plans…')),
            ],
            const SizedBox(height: 16),
            if (ps.purchaseError != null)
              Text(ps.purchaseError!, style: GoogleFonts.inter(color: AppColors.error, fontSize: 13), textAlign: TextAlign.center),
            Center(
              child: TextButton(
                onPressed: () => ps.restore(appState),
                child: const Text('Restore Purchases'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Subscription renews annually. Cancel anytime in Google Play.',
              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
