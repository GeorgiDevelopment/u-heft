import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/model_extensions.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

/// „Erledigt“: eingetragene Impfungen, neueste zuerst. Antippen bearbeitet den Eintrag.
class VaccinationEntriesSection extends StatelessWidget {
  const new({required this.entries, super.key});

  final List<Vaccination> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('${VaccinationTexts.done} (${entries.length})'),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final e in entries.reversed)
                ListTile(
                  leading: Icon(e.vaccine == Vaccines.rsv.id ? Icons.shield_outlined : Icons.vaccines_outlined),
                  title: Text(e.standardVaccine.name),
                  subtitle: Text(
                    [
                      formatDate(e.date),
                      if (e.productName != null) e.productName!,
                      if (e.batchNumber != null) 'Ch.-B. ${e.batchNumber}',
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.vaccinationEdit(e.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
