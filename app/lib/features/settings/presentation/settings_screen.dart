import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/backup/presentation/backup_settings_section.dart';
import 'package:uheft/features/notifications/application/notification_sync.dart';
import 'package:uheft/features/notifications/presentation/notifications_offer_card.dart';
import 'package:uheft/features/sync/presentation/sync_settings_section.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, bool enable) async {
    if (enable) {
      final auth = LocalAuthentication();
      final supported = await auth.isDeviceSupported().catchError((_) => false);
      if (!supported) {
        if (context.mounted) {
          showSnack(context, 'Bitte richte zuerst einen Gerätecode oder Face ID / Fingerabdruck ein.');
        }
        return;
      }
      final ok = await authenticateUser(
        auth,
        'Bestätige, dass du die App-Sperre einschalten möchtest.',
      ).catchError((_) => false);
      if (!ok) return;
    }
    await writeBoolSetting(ref, AppSettings.appLock, value: enable);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockEnabledProvider).value ?? false;
    final vaccinations = ref.watch(vaccinationsEnabledProvider);
    final reminders = watchBool(ref, AppSettings.notifications);
    final permission = ref.watch(notificationPermissionProvider).value ?? true;
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: listPadding(context, top: 0),
        children: [
          const SectionTitle('Funktionen'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Erinnerungen'),
                  subtitle: Text(
                    reminders && !permission
                        ? NotificationsOfferCard.permissionHint
                        : 'Untersuchungen, Termine und Impfungen als Mitteilung',
                  ),
                  value: reminders && permission,
                  onChanged: (v) async {
                    final ok = await setNotificationsEnabled(ref, value: v);
                    if (!ok && context.mounted) showSnack(context, NotificationsOfferCard.permissionHint);
                  },
                ),
                if (reminders && permission)
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Test-Erinnerung senden'),
                    subtitle: const Text('Kommt keine Mitteilung, Akku-Optimierung für U-Heft ausschalten.'),
                    onTap: () => showTestNotification(ref),
                  ),
                SwitchListTile(
                  secondary: const Icon(Icons.vaccines_outlined),
                  title: const Text(VaccinationTexts.featureSwitch),
                  subtitle: Text(vaccinations ? VaccinationTexts.featureSwitchHint : VaccinationTexts.featureOffHint),
                  value: vaccinations,
                  onChanged: (v) => writeBoolSetting(ref, AppSettings.vaccinations, value: v),
                ),
              ],
            ),
          ),
          const SyncSettingsSection(),
          const BackupSettingsSection(),
          const SectionTitle('App-Sperre'),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('App-Sperre'),
              subtitle: const Text('Face ID, Fingerabdruck oder Gerätecode beim Öffnen'),
              value: lock,
              onChanged: (v) => _toggleLock(context, ref, v),
            ),
          ),
          const SectionTitle('Datenschutz'),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('So schützt die App eure Daten'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.about),
            ),
          ),
        ],
      ),
    );
  }
}
