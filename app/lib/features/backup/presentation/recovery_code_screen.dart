import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/backup/application/recovery_code_pdf.dart';

/// Ergebnis des Bildschirms: Code gespeichert oder bewusst ohne Code.
enum BackupSetup { code, withoutCode }

/// Neuen Wiederherstellungscode erzeugen, notieren lassen und speichern – oder
/// (beim ersten Einrichten) ausdrücklich ohne Code sichern.
class RecoveryCodeScreen extends ConsumerStatefulWidget {
  const new({super.key, this.replace = false});

  /// Es gibt schon einen Code (Hinweis: alte Sicherungen brauchen den alten).
  final bool replace;

  @override
  ConsumerState<RecoveryCodeScreen> createState() => _RecoveryCodeScreenState();
}

class _RecoveryCodeScreenState extends ConsumerState<RecoveryCodeScreen> {
  final _code = RecoveryCode.generate();
  final _confirm = TextEditingController();
  bool _noted = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Der Code öffnet jede Sicherung – nicht in Bildschirmfotos (und deren Cloud) oder im App-Umschalter, auch ohne
    // App-Sperre (Sicherheitsaudit B6).
    unawaited(setBlockCapture(reason: 'recovery_code', block: true));
  }

  @override
  void dispose() {
    unawaited(setBlockCapture(reason: 'recovery_code', block: false));
    _confirm.dispose();
    super.dispose();
  }

  bool get _confirmed {
    final typed = _confirm.text.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '').replaceAll('O', '0');
    return typed.replaceAll(RegExp('[IL]'), '1') == _code.groups.last;
  }

  Future<void> _print() async {
    try {
      await Printing.layoutPdf(
        name: 'U-Heft Wiederherstellungscode',
        onLayout: (_) => recoveryCodePdf(_code, ref.read(todayProvider)),
      );
    } on Object {
      if (mounted) showSnack(context, 'Drucken ist gerade nicht möglich. Schreib den Code bitte ab.');
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(appEnvironmentProvider).keys.writeRecoveryCode(_code);
    // Ab jetzt wieder geschützt – die Erlaubnis „ohne Code“ entfällt.
    await writeBoolSetting(ref, AppSettings.backupWithoutCode, value: false);
    ref.invalidate(recoveryCodeSetProvider);
    if (mounted) context.pop(BackupSetup.code);
  }

  /// Ohne Wiederherstellungscode – nur nach ausdrücklicher Bestätigung.
  Future<void> _withoutCode() async {
    // Bestätigen lässt sich erst nach dem Häkchen.
    final ok = await confirm(
      context,
      icon: Icons.lock_open_rounded,
      title: 'Ohne Wiederherstellungscode sichern?',
      message:
          'Die Sicherungsdatei ist dann nicht geschützt: Wer sie bekommt – etwa über einen geteilten Ordner, '
          'ein verlorenes Gerät oder deinen Cloud-Speicher – kann mit der U-Heft-App alle Daten lesen, auch '
          'Untersuchungsergebnisse und Heftseiten.\n\n'
          'Dafür brauchst du beim Wiederherstellen keinen Code. Einen Code kannst du später jederzeit einrichten.',
      acknowledge: 'Ich habe verstanden, dass die Sicherung ungeschützt ist.',
      action: 'Ohne Code sichern',
    );
    if (!ok || !mounted) return;
    await writeBoolSetting(ref, AppSettings.backupWithoutCode, value: true);
    if (mounted) context.pop(BackupSetup.withoutCode);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final withoutCode = ref.watch(boolSettingProvider(AppSettings.backupWithoutCode)).value ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Wiederherstellungscode')),
      body: ListView(
        padding: listPadding(context),
        children: [
          Text(
            'Mit diesem Code öffnest du eine Sicherung wieder – auf diesem oder einem neuen Gerät. '
            'Ohne den Code ist die Sicherung nicht lesbar, auch nicht für uns.',
            style: t.textTheme.bodyLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Schreib ihn auf oder drucke ihn aus und bewahre ihn gut auf, zum Beispiel beim gelben Heft.',
            style: t.textTheme.bodyMedium,
          ),
          if (widget.replace) ...[
            const SizedBox(height: 12),
            const AppCard(
              child: Text(
                'Neue Sicherungen nutzen dann diesen Code. Ältere Sicherungsdateien lassen sich weiterhin nur mit '
                'dem bisherigen Code öffnen.',
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              child: Semantics(
                label: 'Wiederherstellungscode: ${_code.groups.map((g) => g.split('').join(' ')).join(', ')}',
                child: ExcludeSemantics(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      for (final g in _code.groups)
                        Text(
                          g,
                          style: t.textTheme.headlineSmall?.copyWith(
                            fontFamily: 'monospace',
                            fontFamilyFallback: const ['Courier', 'RobotoMono'],
                            letterSpacing: 2,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _print,
              icon: const Icon(Icons.print_outlined),
              label: const Text('Drucken'),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _noted,
            onChanged: (v) => setState(() => _noted = v ?? false),
            title: const Text('Ich habe den Code notiert'),
          ),
          TextField(
            controller: _confirm,
            enabled: _noted,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            decoration: const InputDecoration(labelText: 'Zur Kontrolle: die letzten vier Zeichen'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: _noted && _confirmed && !_saving ? _save : null,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Code speichern'),
              ),
              // Nur beim ersten Einrichten – wer schon ohne Code sichert, ist hier, um einen einzurichten.
              if (!widget.replace && !withoutCode)
                TextButton(
                  onPressed: _saving ? null : _withoutCode,
                  child: const Text('Ohne Wiederherstellungscode sichern'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
