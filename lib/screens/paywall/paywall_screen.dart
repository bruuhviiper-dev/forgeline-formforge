import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _pickLifetime = false;
  bool _purchasing = false;
  bool _restoring = false;

  static const _features = [
    (LucideIcons.infinity,    'Unlimited form fills'),
    (LucideIcons.penLine,     'Unlimited signatures'),
    (LucideIcons.zap,         'Priority processing'),
    (LucideIcons.shieldCheck, 'Offline entitlement'),
  ];

  @override
  Widget build(BuildContext context) {
    final svc   = context.watch<PurchaseService>();
    final theme = Theme.of(context);

    final annualPlan   = svc.products.where((p) => p.id.endsWith('_annual')).firstOrNull;
    final lifetimePlan = svc.products.where((p) => p.id.contains('lifetime')).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('FormForge Pro'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Center(
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(LucideIcons.crown, size: 40, color: AppColors.accent),
            ),
          ),
          const SizedBox(height: 16),
          Text('Go Pro', textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Unlock everything — no limits, no ads.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ..._features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(f.$1, size: 16, color: AppColors.accent),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(f.$2, style: theme.textTheme.bodyMedium)),
              ],
            ),
          )),
          const SizedBox(height: 24),
          if (svc.products.isEmpty)
            _OfflineMessage()
          else ...[
            if (annualPlan != null)
              _PlanTile(
                selected: !_pickLifetime,
                badge: '7-DAY FREE TRIAL',
                title: 'Annual',
                price: annualPlan.price,
                sub: 'per year, billed annually',
                onTap: () => setState(() => _pickLifetime = false),
                theme: theme,
              ),
            if (lifetimePlan != null) ...[
              const SizedBox(height: 10),
              _PlanTile(
                selected: _pickLifetime,
                badge: 'ONE-TIME',
                title: 'Lifetime',
                price: lifetimePlan.price,
                sub: 'pay once, own forever',
                onTap: () => setState(() => _pickLifetime = true),
                theme: theme,
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _purchasing ? null : () {
                  final product = _pickLifetime ? lifetimePlan : annualPlan;
                  if (product != null) _purchase(svc, product);
                },
                child: _purchasing
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_pickLifetime
                        ? 'Buy Lifetime — ${lifetimePlan?.price ?? ""}'
                        : 'Start Free Trial'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: _restoring ? null : () => _restore(svc),
              child: _restoring
                  ? const SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Restore Purchases'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Subscriptions renew automatically.\nCancel anytime in Google Play.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Future<void> _purchase(PurchaseService svc, ProductDetails product) async {
    setState(() => _purchasing = true);
    try {
      await svc.purchase(product);
      if (mounted && svc.isPro) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Purchase failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _restore(PurchaseService svc) async {
    setState(() => _restoring = true);
    await svc.restore();
    if (!mounted) return;
    setState(() => _restoring = false);
    if (svc.isPro) {
      if (mounted) Navigator.of(context).pop();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No active subscription found.')),
        );
      }
    }
  }
}

class _PlanTile extends StatelessWidget {
  final bool selected;
  final String badge, title, price, sub;
  final VoidCallback onTap;
  final ThemeData theme;

  const _PlanTile({
    required this.selected, required this.badge, required this.title,
    required this.price, required this.sub, required this.onTap, required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.accent : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? AppColors.accent.withValues(alpha: 0.06)
              : theme.colorScheme.surfaceContainerHighest,
        ),
        child: Row(
          children: [
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: selected ? AppColors.accent : theme.colorScheme.outlineVariant,
                    width: 2),
                color: selected ? AppColors.accent : Colors.transparent,
              ),
              child: selected
                  ? const Icon(LucideIcons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(badge,
                            style: const TextStyle(
                                fontSize: 9, fontWeight: FontWeight.w700,
                                color: Colors.white, letterSpacing: 0.4)),
                      ),
                    ],
                  ),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _OfflineMessage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: const Column(
        children: [
          Icon(LucideIcons.wifiOff, size: 32, color: AppColors.textSecondary),
          SizedBox(height: 10),
          Text(
            'Connect to the internet to view pricing.\nAll free features work offline.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}