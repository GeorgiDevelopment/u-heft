import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/scan/application/scan_import.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';
import 'package:uheft/features/scan/domain/extractors.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';
import 'package:uheft/features/scan/presentation/crop_screen.dart';
import 'package:uheft/features/scan/presentation/widgets/collect_view.dart';
import 'package:uheft/features/scan/presentation/widgets/page_strip.dart';
import 'package:uheft/features/scan/presentation/widgets/review_view.dart';
import 'package:uheft/features/scan/presentation/widgets/scanned_page.dart';
import 'package:uheft/features/scan/presentation/widgets/start_view.dart';

enum _Phase { start, collect, processing, review }

class ScanScreen extends ConsumerStatefulWidget {
  const new({super.key, this.examId, this.onboarding = false});

  /// Untersuchung, von der aus gescannt wurde (Vorauswahl).
  final String? examId;
  final bool onboarding;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  _Phase _phase = _Phase.start;

  /// Aufgenommene, fertig zugeschnittene Seiten vor der Texterkennung.
  final _captured = <String>[];
  final _pages = <ScannedPage>[];
  final _controller = PageController();
  int _index = 0;
  String _progress = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Hat Android die App während der Kamera beendet, liegt das Foto noch bereit.
    Future.microtask(() async {
      final lost = await ref.read(documentCaptureProvider).lostPhotos().catchError((_) => const <String>[]);
      if (lost.isNotEmpty && mounted) await _add(lost, crop: true);
    });
  }

  @override
  void dispose() {
    // Nicht übernommene Seiten nicht unverschlüsselt liegen lassen.
    [..._captured, ..._pages.where((p) => !p.saved).map((p) => p.path)].forEach(_delete);
    for (final p in _pages) {
      p.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  static void _delete(String path) {
    final f = File(path);
    if (f.existsSync()) f.deleteSync();
  }

  Future<void> _capture({required bool camera}) async {
    final capture = ref.read(documentCaptureProvider);
    List<String> paths;
    try {
      paths = camera ? await capture.camera() : await capture.gallery();
    } on Object catch (e) {
      if (mounted) showSnack(context, captureErrorMessage(e));
      return;
    }
    if (paths.isEmpty || !mounted) return;
    await _add(paths, crop: !capture.cropsPages);
  }

  /// Übernimmt Fotos in die Sammlung – auf Android mit Zuschnitt je Seite.
  Future<void> _add(List<String> paths, {required bool crop}) async {
    final tools = ref.read(pageImageToolsProvider);
    setState(() => _busy = true);
    try {
      for (final path in paths) {
        if (!crop) {
          _captured.add(path);
          continue;
        }
        String? prepared;
        try {
          final image = await tools.prepare(path);
          prepared = image.path;
          if (!mounted) return;
          final corners = await CropScreen.show(context, image);
          if (corners != null) _captured.add(await tools.warp(image.path, corners));
        } on Object {
          if (mounted) showSnack(context, 'Das Foto konnte nicht verarbeitet werden. Bitte erneut aufnehmen.');
        } finally {
          // Original und Zwischenstand sofort löschen – übrig bleibt nur die zugeschnittene Seite.
          _delete(path);
          if (prepared != null) _delete(prepared);
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted || _captured.isEmpty) return;
    // Beim Deckblatt im Onboarding gibt es nur eine Seite – direkt erkennen.
    if (widget.onboarding) {
      await _process();
    } else {
      setState(() => _phase = _Phase.collect);
    }
  }

  void _removeCaptured(int i) => setState(() {
    _delete(_captured.removeAt(i));
    if (_captured.isEmpty) _phase = _Phase.start;
  });

  Future<void> _process() async {
    final paths = [..._captured];
    _captured.clear();
    setState(() => _phase = _Phase.processing);
    final recognizer = ref.read(textRecognizerProvider);
    final child = ref.read(currentChildProvider);
    const classifier = PageClassifier();
    const extractor = PageExtractor();
    for (var i = 0; i < paths.length; i++) {
      setState(() => _progress = 'Seite ${i + 1} von ${paths.length} wird gelesen …');
      OcrResult ocr;
      var failed = false;
      try {
        ocr = await recognizer.recognize(paths[i]);
      } on Object {
        ocr = const OcrResult([]);
        failed = true;
      }
      final type = classifier.classify(ocr);
      final extracted = extractor.extract(type, ocr, birthDate: child?.birthDate, today: ref.read(todayProvider));
      final examId = (type.examId != null && type.confidence >= 0.6) ? type.examId : (widget.examId ?? type.examId);
      _pages.add(
        ScannedPage(path: paths[i], ocr: ocr, type: type, extracted: extracted, examId: examId, ocrFailed: failed),
      );
    }
    if (!mounted) return;
    setState(() {
      _phase = _Phase.review;
      _index = 0;
    });
  }

  /// Seite verschlüsselt speichern und Werte übernehmen.
  Future<void> _store(ScannedPage page) async {
    final child = ref.read(currentChildProvider);
    if (child == null || page.saved) return;
    try {
      await ref
          .read(scanImportProvider)
          .storePage(childId: child.id, page: page.toImport(), today: ref.read(todayProvider));
    } on Object {
      if (mounted) showSnack(context, 'Die Seite konnte nicht gespeichert werden. Bitte versuche es noch einmal.');
      return;
    }
    if (mounted) setState(() => page.saved = true);
  }

  Future<void> _save(ScannedPage page) async {
    await _store(page);
    if (!mounted) return;
    _next();
  }

  /// Zur nächsten noch nicht gespeicherten Seite – oder fertig.
  void _next() {
    final open = [
      for (var i = 0; i < _pages.length; i++)
        if (!_pages[i].saved && !_pages[i].skipped) i,
    ];
    if (open.isEmpty) return _finish();
    final target = open.firstWhere((i) => i > _index, orElse: () => open.first);
    _controller.animateToPage(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  bool _isConfident(ScannedPage p) => !p.saved && p.examId != null && p.type.confidence >= 0.6;

  /// Alle sicher erkannten Seiten in einem Rutsch speichern.
  Future<void> _saveAllConfident() async {
    setState(() => _busy = true);
    try {
      for (final p in _pages.where(_isConfident).toList()) {
        await _store(p);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (_pages.every((p) => p.saved)) return _finish();
    showSnack(context, 'Gespeichert. Bitte prüfe noch die übrigen Seiten.');
    _next();
  }

  void _finish() {
    final saved = _pages.where((p) => p.saved).toList();
    final examIds = saved.map((p) => p.examId).whereType<String>().toSet();
    final messenger = ScaffoldMessenger.of(context);
    final titles = examIds.map((id) => examById[id]?.title ?? id).join(', ');
    final n = saved.length;
    final pagesText = n == 1 ? '1 Seite' : '$n Seiten';
    final message = n == 0
        ? null
        : (examIds.isEmpty ? '$pagesText verschlüsselt gespeichert' : '$pagesText für $titles gespeichert');
    // Ergebnisseite gescannt → Ergebnis zeigen, sonst die Heftseiten.
    final tab = saved.any((p) => p.type.section == PageSection.results) ? 0 : 1;
    if (examIds.length == 1 && examIds.first == widget.examId) {
      // Kam vom Untersuchungsdetail: zurück statt eine zweite Kopie zu öffnen.
      context.pop(tab);
    } else if (examIds.length == 1) {
      context.pushReplacement(Routes.exam(examIds.first, tab: tab));
    } else {
      context.pop();
    }
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
    }
  }

  Future<bool> _confirmDiscard() => confirm(
    context,
    title: 'Aufnahmen verwerfen?',
    message: 'Die fotografierten Seiten wurden noch nicht gespeichert.',
    action: 'Verwerfen',
    cancel: 'Weiter scannen',
  );

  bool get _hasUnsaved => _captured.isNotEmpty || _pages.any((p) => !p.saved && !p.skipped);

  @override
  Widget build(BuildContext context) {
    final confident = _pages.where(_isConfident).length;
    return PopScope(
      canPop: !_hasUnsaved || _phase == _Phase.processing,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          _captured.clear();
          for (final p in _pages) {
            p.skipped = true;
          }
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (_phase) {
            _Phase.review => 'Seite ${_index + 1} von ${_pages.length} prüfen',
            _Phase.collect => _captured.length == 1 ? '1 Seite aufgenommen' : '${_captured.length} Seiten aufgenommen',
            _ => 'Heft scannen',
          }),
          actions: [
            if (_phase == _Phase.review && _pages.length > 1 && confident > 0)
              TextButton(
                onPressed: _busy ? null : _saveAllConfident,
                child: Text(
                  confident == _pages.where((p) => !p.saved).length ? 'Alle übernehmen' : '$confident übernehmen',
                ),
              ),
          ],
          bottom: _phase == _Phase.review && _pages.length > 1
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(76),
                  child: PageStrip(
                    pages: _pages,
                    index: _index,
                    onTap: (i) => _controller.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    ),
                  ),
                )
              : null,
        ),
        body: Stack(
          children: [
            switch (_phase) {
              _Phase.start => ScanStartView(
                onboarding: widget.onboarding,
                examTitle: widget.examId == null ? null : examById[widget.examId]?.title,
                onCamera: () => _capture(camera: true),
                onGallery: () => _capture(camera: false),
              ),
              _Phase.collect => CollectView(
                pages: _captured,
                onCamera: () => _capture(camera: true),
                onGallery: () => _capture(camera: false),
                onRemove: _removeCaptured,
                onDone: _process,
              ),
              _Phase.processing => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(_progress),
                    const SizedBox(height: 4),
                    Text('Die Texterkennung läuft nur auf deinem Gerät.', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              _Phase.review => PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => PageReviewView(
                  page: _pages[i],
                  onboarding: widget.onboarding || ref.watch(currentChildProvider) == null,
                  onSave: () => _save(_pages[i]),
                  onSkip: () {
                    setState(() => _pages[i].skipped = true);
                    _next();
                  },
                  onChanged: () => setState(() {}),
                ),
              ),
            },
            if (_busy) const Positioned(left: 0, right: 0, top: 0, child: LinearProgressIndicator()),
          ],
        ),
      ),
    );
  }
}

/// Meldung, wenn Kamera oder Fotos nicht geöffnet werden konnten.
@visibleForTesting
String captureErrorMessage(Object error) => switch (error) {
  PlatformException(:final code) when code.contains('access_denied') =>
    'U-Heft darf nicht auf Kamera bzw. Fotos zugreifen. Du kannst den Zugriff in den Systemeinstellungen für '
        'U-Heft erlauben.',
  _ => 'Kamera oder Fotos konnten nicht geöffnet werden. Bitte versuche es noch einmal.',
};
