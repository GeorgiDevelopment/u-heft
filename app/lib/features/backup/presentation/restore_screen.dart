import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/backup/application/restore_controller.dart';
import 'package:uheft/features/children/data/children_repository.dart';

/// „Aus Sicherung wiederherstellen“ – im Onboarding und in den Einstellungen.
class RestoreScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final hasData = ref.read(childrenProvider).value?.isNotEmpty ?? false;
    if (hasData) {
      final ok = await confirm(
        context,
        title: 'Daten ersetzen?',
        message:
            'Alle Daten auf diesem Gerät werden durch die Sicherung ersetzt. Das lässt sich nicht rückgängig machen.',
        action: 'Ersetzen',
      );
      if (!ok) return;
    }
    await ref.read(restoreControllerProvider.notifier).restore();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(restoreControllerProvider);
    final controller = ref.read(restoreControllerProvider.notifier);
    final t = Theme.of(context);
    final file = state.file;
    final preview = state.preview;
    return Scaffold(
      appBar: AppBar(title: const Text('Wiederherstellen')),
      body: ListView(
        padding: listPadding(context),
        children: [
          Text(
            'Wähle eine Sicherungsdatei (Endung .uheft) – zum Beispiel aus iCloud Drive, deinem Cloud-Ordner oder '
            'den Downloads – und gib den Wiederherstellungscode ein, falls die Sicherung einen hat.',
            style: t.textTheme.bodyLarge,
          ),
          const SectionTitle('1. Sicherungsdatei'),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined),
              title: Text(file == null ? 'Keine Datei gewählt' : p.basename(file.path)),
              trailing: TextButton(
                onPressed: state.busy ? null : controller.pickFile,
                child: Text(file == null ? 'Wählen' : 'Andere'),
              ),
            ),
          ),
          if (file != null && !state.protected && preview != null)
            const AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.lock_open_rounded),
                title: Text('Ohne Wiederherstellungscode gesichert'),
                subtitle: Text('Diese Sicherung ist nicht durch einen Code geschützt – ein Code ist nicht nötig.'),
              ),
            ),
          if (file != null && state.protected) ...[
            const SectionTitle('2. Wiederherstellungscode'),
            TextField(
              controller: _code,
              enabled: !state.busy,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              decoration: const InputDecoration(labelText: 'Code (XXXX-XXXX-…)'),
              onSubmitted: controller.check,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: state.busy ? null : () => controller.check(_code.text),
                child: const Text('Prüfen'),
              ),
            ),
          ],
          if (state.error != null)
            AppCard(
              tone: CardTone.warning,
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded),
                  const SizedBox(width: Gap.m),
                  Expanded(child: Text(state.error!)),
                ],
              ),
            ),
          if (preview != null) ...[
            SectionTitle('${state.protected ? 3 : 2}. Inhalt der Sicherung'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text('Gesichert am ${formatDateTime(preview.createdAt)}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.child_care_rounded),
                    title: Text(preview.childNames.isEmpty ? 'Keine Kinder' : preview.childNames.join(', ')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: Text('${preview.scanCount} Heftseiten'),
                  ),
                ],
              ),
            ),
          ],
          if (state.busy)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      bottomNavigationBar: preview == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: state.busy ? null : _restore,
                  icon: const Icon(Icons.settings_backup_restore_rounded),
                  label: const Text('Wiederherstellen'),
                ),
              ),
            ),
    );
  }
}
