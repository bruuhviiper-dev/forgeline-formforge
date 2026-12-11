import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/filled_form.dart';
import '../../data/repositories/form_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = FormRepository();
  List<FilledForm> _forms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final forms = await _repo.getAll();
    if (mounted) setState(() { _forms = forms; _loading = false; });
  }

  Future<void> _pickAndFill() async {
    final appState = context.read<AppState>();
    if (!appState.canFill) {
      context.push('/paywall');
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.single.path == null) return;
    if (mounted) context.push('/fill', extra: result.files.single.path!);
  }

  Future<void> _delete(FilledForm form) async {
    await _repo.delete(form.id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text('FormForge', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        actions: [
          if (!appState.isPro)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () => context.push('/paywall'),
                child: Text('Pro', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _forms.isEmpty
              ? _EmptyState(onTap: _pickAndFill)
              : _FormList(forms: _forms, onDelete: _delete),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndFill,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.filePlus),
        label: Text(
          appState.isPro ? 'Fill PDF' : 'Fill PDF (${appState.fillsLeft} left)',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.fileText, size: 40, color: AppColors.accent),
            ),
            const SizedBox(height: 20),
            Text('No filled forms yet', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to pick a PDF form and start filling it.',
              style: GoogleFonts.inter(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onTap,
              icon: const Icon(LucideIcons.filePlus),
              label: const Text('Fill a PDF Form'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormList extends StatelessWidget {
  final List<FilledForm> forms;
  final Future<void> Function(FilledForm) onDelete;
  const _FormList({required this.forms, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: forms.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) {
        final f = forms[i];
        return Card(
          child: ListTile(
            leading: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(LucideIcons.fileCheck, color: AppColors.accent),
            ),
            title: Text(f.originalName, style: GoogleFonts.inter(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${f.pageCount} page${f.pageCount == 1 ? '' : 's'} · ${_fmt(f.createdAt)}',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
            ),
            trailing: IconButton(
              icon: const Icon(LucideIcons.trash2, size: 18, color: AppColors.textSecondary),
              onPressed: () => onDelete(f),
            ),
            onTap: f.savedPath != null ? () => context.push('/fill', extra: f.savedPath!) : null,
          ),
        );
      },
    );
  }

  String _fmt(DateTime dt) {
    return '${dt.month}/${dt.day}/${dt.year}';
  }
}
