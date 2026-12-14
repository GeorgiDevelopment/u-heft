import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/backup/domain/backup_status.dart';
import 'package:uheft/features/backup/presentation/recovery_code_screen.dart';

/// Abschnitt „Sicherung“ in den Einstellungen.
class BackupSettingsSection extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BackupSettingsSection> createState() => _BackupSettingsSectionState();
}

class _BackupSettingsSectionState extends ConsumerState<BackupSettingsSection> {
  bool _busy = false;

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setUp({bool replace = false}) async {
    final hadFolder = ref.read(backupFolderInfoProvider).value != null;
    final result = await context.push<BackupSetup>(Routes.backupCode(replace: replace));
    if (result == null || !mounted || replace) return;
    // Wer schon einen Ordner hat (z. B. bisher ohne Code), sichert gleich neu.
    hadFolder ? await _guard(_runNow) : await _pickFolder();
  }

  Future<void> _pickFolder() => _guard(() async {
    try {
      final info = await ref.read(backupFolderProvider).pick();
      ref.invalidate(backupFolderInfoProvider);
      if (info != null) await _runNow();
    } on Object {
      if (mounted) showSnack(context, 'Der Ordner konnte nicht gewählt werden.');
    }
  });

  Future<void> _runNow() async {
    final status = await ref.read(backupServiceProvider).runToFolder();
    if (!mounted) return;
    showSnack(context, status.problem?.message ?? 'Gesichert.');
  }

  Future<void> _share() => _guard(() async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      final file = await ref.read(backupServiceProvider).createFile();
      try {
        await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin));
      } finally {
        if (file.existsSync()) await file.delete();
      }
    } on Object {
      if (mounted) showSnack(context, 'Die Sicherung konnte nicht erstellt werden. Ist genug Speicher frei?');
    }
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final codeSet = ref.watch(recoveryCodeSetProvider).value ?? false;
    final withoutCode = !codeSet && (ref.watch(boolSettingProvider(AppSettings.backupWithoutCode)).value ?? false);
    final folder = ref.watch(backupFolderInfoProvider).value;
    final status = ref.watch(backupStatusProvider);
    final problem = status.problem;
    final lastAt = status.lastAt;
    final upToDate = ref.watch(backupUpToDateProvider).value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Sicherung'),
        if (!codeSet && !withoutCode)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Noch keine Sicherung', style: t.textTheme.titleMedium)),
                    const InfoButton(
                      title: 'Sicherung',
                      text:
                          'Die Daten liegen nur auf diesem Gerät. Mit einer verschlüsselten Sicherung nimmst du sie '
                          'auf ein neues Gerät mit – automatisch in einen Ordner deiner Wahl, z. B. iCloud Drive oder '
                          'deinen Cloud-Speicher. Gesichert wird nach Änderungen, wenn du die App öffnest oder verlässt '
                          '(höchstens alle 10 Minuten); die letzten drei Sicherungen bleiben erhalten.',
                    ),
                  ],
                ),
                Text('Damit kommen deine Daten auf ein neues Gerät.', style: t.muted),
                const SizedBox(height: Gap.m),
                FilledButton.icon(
                  onPressed: _busy ? null : _setUp,
                  icon: const Icon(Icons.shield_outlined),
                  label: const Text('Sicherung einrichten'),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (withoutCode)
                  ListTile(
                    leading: Icon(Icons.lock_open_rounded, color: t.colorScheme.error),
                    title: const Text('Ohne Wiederherstellungscode'),
                    subtitle: const Text('Wer eine Sicherungsdatei hat, kann die Daten lesen.'),
                    trailing: TextButton(onPressed: _busy ? null : _setUp, child: const Text('Code einrichten')),
                  ),
                ListTile(
                  leading: Icon(
                    problem != null ? Icons.warning_amber_rounded : Icons.cloud_done_outlined,
                    color: problem != null ? t.colorScheme.error : t.colorScheme.primary,
                  ),
                  title: Text(lastAt == null ? 'Noch nicht gesichert' : 'Letzte Sicherung: ${formatDateTime(lastAt)}'),
                  subtitle: problem != null
                      ? Text(problem.message)
                      : lastAt != null && upToDate
                      ? const Text('Seitdem nichts geändert')
                      : null,
                ),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(folder?.name ?? 'Kein Ordner gewählt'),
                  subtitle: const Text('Automatisch nach Änderungen'),
                  trailing: TextButton(
                    onPressed: _busy ? null : _pickFolder,
                    child: Text(folder == null || problem == BackupProblem.folderUnavailable ? 'Wählen' : 'Ändern'),
                  ),
                ),
                if (folder != null)
                  ListTile(
                    leading: const Icon(Icons.backup_outlined),
                    title: const Text('Jetzt sichern'),
                    enabled: !_busy,
                    onTap: () => _guard(_runNow),
                  ),
                ListTile(
                  leading: const Icon(Icons.ios_share_rounded),
                  title: const Text('Sicherung teilen'),
                  subtitle: Text(
                    withoutCode ? 'Als Datei – ungeschützt' : 'Als Datei – ohne Wiederherstellungscode nicht lesbar',
                  ),
                  enabled: !_busy,
                  onTap: _share,
                ),
                if (codeSet)
                  ListTile(
                    leading: const Icon(Icons.key_outlined),
                    title: const Text('Neuen Wiederherstellungscode erzeugen'),
                    enabled: !_busy,
                    onTap: () => _setUp(replace: true),
                  ),
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.settings_backup_restore_rounded),
            title: const Text('Aus Sicherung wiederherstellen'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.restore),
          ),
        ),
      ],
    );
  }
}
