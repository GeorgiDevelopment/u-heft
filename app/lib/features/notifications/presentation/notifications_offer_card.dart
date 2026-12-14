import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/notifications/application/notification_sync.dart';

/// Einmaliges Angebot in der Übersicht: Erinnerungen einschalten. Die
/// Berechtigung fragt das System erst nach dem Tippen auf „Einschalten“.
class NotificationsOfferCard extends ConsumerWidget {
  const new({super.key});

  static const permissionHint =
      'Mitteilungen sind für U-Heft nicht erlaubt. Du kannst sie in den Systemeinstellungen einschalten.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solange die Einstellungen laden: nicht anzeigen (kein Aufblitzen).
    final enabled = ref.watch(boolSettingProvider(AppSettings.notifications)).value ?? true;
    final dismissed = ref.watch(boolSettingProvider(AppSettings.notificationsOfferDismissed)).value ?? true;
    if (enabled || dismissed) return const SizedBox.shrink();
    final t = Theme.of(context);

    Future<void> dismiss() => writeBoolSetting(ref, AppSettings.notificationsOfferDismissed, value: true);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        color: t.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.notifications_active_outlined, color: t.colorScheme.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Erinnerungen', style: t.textTheme.titleMedium)),
                  IconButton(tooltip: 'Schließen', onPressed: dismiss, icon: const Icon(Icons.close_rounded)),
                ],
              ),
              const Text(
                'Die App erinnert dich, wenn der Zeitraum einer Untersuchung beginnt, am Abend vor einem Termin und '
                'wenn laut Impfkalender eine Impfung ansteht – ganz ohne Internet.',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(onPressed: dismiss, child: const Text('Nein danke')),
                    FilledButton.tonal(
                      onPressed: () async {
                        final ok = await setNotificationsEnabled(ref, value: true);
                        if (!ok && context.mounted) showSnack(context, permissionHint);
                      },
                      child: const Text('Einschalten'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
