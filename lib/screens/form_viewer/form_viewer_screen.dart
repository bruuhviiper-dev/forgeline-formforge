import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:uuid/uuid.dart';
import '../../core/common/app_state.dart';
import '../../data/models/filled_form.dart';
import '../../data/repositories/form_repository.dart';

class FormViewerScreen extends StatefulWidget {
  final String pdfPath;
  const FormViewerScreen({super.key, required this.pdfPath});
  @override
  State<FormViewerScreen> createState() => _FormViewerScreenState();
}

class _FormViewerScreenState extends State<FormViewerScreen> {
  final _controller = PdfViewerController();
  final _repo = FormRepository();
  bool _saving = false;
  String? _savedPath;

  String get _fileName => p.basenameWithoutExtension(widget.pdfPath);

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final bytes = await _controller.saveDocument();
      final dir = await getApplicationDocumentsDirectory();
      final outPath = p.join(dir.path, '${_fileName}_filled_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await File(outPath).writeAsBytes(bytes);

      if (!mounted) return;
      final appState = context.read<AppState>();
      final form = FilledForm(
        id: const Uuid().v4(),
        originalPath: widget.pdfPath,
        originalName: p.basename(widget.pdfPath),
        savedPath: outPath,
        createdAt: DateTime.now(),
        savedAt: DateTime.now(),
        pageCount: _controller.pageCount,
      );
      await _repo.insert(form);
      await appState.recordFill();

      setState(() { _savedPath = outPath; _saving = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Form saved!')),
        );
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    }
  }

  Future<void> _share() async {
    final path = _savedPath;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Save the form first')),
      );
      return;
    }
    await Share.shareXFiles([XFile(path)], subject: '$_fileName (filled)');
  }

  Future<void> _open() async {
    final path = _savedPath;
    if (path == null) return;
    await OpenFile.open(path);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/home')),
        title: Text(_fileName, style: GoogleFonts.inter(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_savedPath != null)
            IconButton(
              icon: const Icon(LucideIcons.folderOpen),
              tooltip: 'Open',
              onPressed: _open,
            ),
          IconButton(
            icon: const Icon(LucideIcons.share2),
            tooltip: 'Share',
            onPressed: _savedPath != null ? _share : null,
          ),
        ],
      ),
      body: SfPdfViewer.file(
        File(widget.pdfPath),
        controller: _controller,
        canShowScrollHead: true,
        canShowScrollStatus: true,
        enableDoubleTapZooming: true,
        interactionMode: PdfInteractionMode.pan,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(LucideIcons.save),
                  label: Text(_saving ? 'Saving…' : (_savedPath != null ? 'Save Again' : 'Save Filled PDF')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
