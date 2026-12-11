import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final ps = context.watch<PurchaseService>();

    return Scaffold(
      appBar: AppBar(title: Text('Settings', style: GoogleFonts.inter(fontWeight: FontWeight.w700))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!appState.isPro) _ProBanner(onTap: () => context.push('/paywall')),
          if (!appState.isPro) const SizedBox(height: 16),

          _SectionLabel('Appearance'),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(LucideIcons.sun),
                title: const Text('Theme'),
                trailing: DropdownButton<ThemeMode>(
                  value: appState.themeMode,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                    DropdownMenuItem(value: ThemeMode.light,  child: Text('Light')),
                    DropdownMenuItem(value: ThemeMode.dark,   child: Text('Dark')),
                  ],
                  onChanged: (m) { if (m != null) appState.setThemeMode(m); },
                ),
              ),
            ]),
          ),

          const SizedBox(height: 16),
          _SectionLabel('Account'),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(LucideIcons.refreshCw),
                title: const Text('Restore Purchases'),
                onTap: () => ps.restore(appState),
              ),
            ]),
          ),

          const SizedBox(height: 16),
          _SectionLabel('Legal'),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(LucideIcons.shieldCheck),
                title: const Text('Privacy Policy'),
                trailing: const Icon(LucideIcons.externalLink, size: 16),
                onTap: () => launchUrl(Uri.parse('https://bruuhviiper-dev.github.io/privacidade-formforge.html')),
              ),
            ]),
          ),

          const SizedBox(height: 24),
          _MoreFromForgeline(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
  );
}

class _ProBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _ProBanner({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.accent, AppColors.accentDark]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(LucideIcons.zap, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upgrade to Pro', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w700)),
          Text('Unlimited fills + signatures', style: GoogleFonts.inter(color: Colors.white70, fontSize: 13)),
        ])),
        const Icon(LucideIcons.chevronRight, color: Colors.white),
      ]),
    ),
  );
}

class _MoreFromForgeline extends StatelessWidget {
  static const _apps = [
    _ForgelineApp('ScanForge', 'com.forgelinelabs.scanforge', 'PDF Scanner & OCR', LucideIcons.scanLine),
    _ForgelineApp('QRForge',   'com.forgelinelabs.qrforge',  'QR & Barcode Tools', LucideIcons.qrCode),
    _ForgelineApp('PDFForge',  'com.forgelinelabs.pdfforge',  'PDF Reader & Editor', LucideIcons.fileText),
    _ForgelineApp('SignForge', 'com.forgelinelabs.signforge', 'Sign Documents', LucideIcons.penLine),
    _ForgelineApp('MergeForge','com.forgelinelabs.mergeforge','Merge & Split PDFs', LucideIcons.layers),
    _ForgelineApp('CompressForge','com.forgelinelabs.compressforge','Compress PDFs & Images', LucideIcons.fileDown),
  ];

  const _MoreFromForgeline();

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text('More from Forgeline', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ),
      Card(
        child: Column(children: _apps.map((a) => ListTile(
          leading: Icon(a.icon, color: AppColors.accent),
          title: Text(a.name, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
          subtitle: Text(a.description, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
          trailing: const Icon(LucideIcons.externalLink, size: 16),
          onTap: () => launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=${a.packageName}')),
        )).toList()),
      ),
    ]);
  }
}

class _ForgelineApp {
  final String name, packageName, description;
  final IconData icon;
  const _ForgelineApp(this.name, this.packageName, this.description, this.icon);
}
