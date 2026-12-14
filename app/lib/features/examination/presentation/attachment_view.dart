import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/examination/data/attachments_repository.dart';

/// Scannt Seiten zu einer Untersuchung und zeigt danach den passenden Tab der
/// Untersuchung (der Scan kehrt hierher zurück, statt eine Kopie zu öffnen).
Future<void> scanForExam(BuildContext context, String examId) async {
  final tabs = DefaultTabController.maybeOf(context);
  final tab = await context.push<int>(Routes.scan(examId: examId));
  if (tab != null) tabs?.animateTo(tab);
}

/// Noch keine gescannten Seiten – mit Knopf zum Scannen.
class NoPagesYet extends StatelessWidget {
  const new({required this.examId, super.key});

  final String examId;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.photo_library_outlined,
    title: 'Noch keine Seiten',
    message: 'Scanne die Seiten dieser Untersuchung, um das Original immer dabei zu haben.',
    action: FilledButton.icon(
      onPressed: () => scanForExam(context, examId),
      icon: const Icon(Icons.document_scanner_rounded),
      label: const Text('Seiten scannen'),
    ),
  );
}

class AttachmentGrid extends ConsumerWidget {
  const new({required this.childId, required this.examinationId, required this.examId, super.key});

  final String childId;
  final String examinationId;
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attachmentsProvider((childId, examinationId)));
    final list = state.value ?? const <Attachment>[];
    if (!state.hasValue) return AsyncGate(state: state, child: const SizedBox.shrink());
    if (list.isEmpty) {
      return NoPagesYet(examId: examId);
    }
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: list.length + 1,
      itemBuilder: (context, i) => i < list.length
          ? _Thumb(attachment: list[i])
          : Card(
              color: scheme.surfaceContainerHigh,
              child: InkWell(
                borderRadius: AppRadius.card,
                onTap: () => scanForExam(context, examId),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 36, color: scheme.primary),
                    const SizedBox(height: 8),
                    const Text('Seiten hinzufügen'),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Thumb extends ConsumerWidget {
  const new({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Verdeckt nicht beobachten: Dann gibt der Provider die entschlüsselten Bytes frei.
    final image = AppLockGate.isCovered(context) ? null : ref.watch(decryptedImageProvider(attachment.fileName));
    return Semantics(
      button: true,
      label: 'Heftseite vom ${formatDate(attachment.createdAt)} öffnen',
      child: InkWell(
        borderRadius: AppRadius.button,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => AttachmentViewer(attachment: attachment), fullscreenDialog: true),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.button,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: image?.when(
              data: (bytes) => Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 400),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
      ),
    );
  }
}

class AttachmentViewer extends ConsumerWidget {
  const new({required this.attachment, super.key});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = AppLockGate.isCovered(context) ? null : ref.watch(decryptedImageProvider(attachment.fileName));
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Seite vom ${formatDate(attachment.createdAt)}'),
        actions: [
          IconButton(
            tooltip: 'Seite löschen',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await confirm(
                context,
                title: 'Seite löschen?',
                message: 'Das Bild wird von diesem Gerät entfernt. Eingetragene Werte bleiben erhalten.',
                action: 'Löschen',
              );
              if (!ok) return;
              await ref.read(attachmentsRepositoryProvider).remove(attachment.id);
              await ref.read(fileCryptoProvider).delete(attachment.fileName);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: image?.when(
        data: (bytes) => InteractiveViewer(maxScale: 5, child: Center(child: Image.memory(bytes))),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(
            'Bild konnte nicht geöffnet werden',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
          ),
        ),
      ),
    );
  }
}
