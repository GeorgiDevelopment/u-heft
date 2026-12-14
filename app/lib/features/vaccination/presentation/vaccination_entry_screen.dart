import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/model_extensions.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/vaccination/application/record_vaccinations.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

/// Impfungen eintragen (Datum + angehakte Standard-Impfstoffe) oder einen Eintrag ändern.
class VaccinationEntryScreen extends ConsumerStatefulWidget {
  const new({super.key, this.vaccinationId, this.preselected, this.date, this.visitId});

  /// Vorhandenen Eintrag ändern.
  final String? vaccinationId;

  /// Vorausgewählte Impfstoff-IDs; ohne Angabe die laut Impfkalender jetzt empfohlenen.
  final List<String>? preselected;
  final DateTime? date;

  /// Eintragen schließt diesen geplanten Impftermin ab.
  final String? visitId;

  @override
  ConsumerState<VaccinationEntryScreen> createState() => _VaccinationEntryScreenState();
}

class _VaccinationEntryScreenState extends ConsumerState<VaccinationEntryScreen> {
  final _product = TextEditingController();
  final _batch = TextEditingController();
  final _practice = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date = widget.date ?? ref.read(todayProvider);
  Set<Vaccine>? _selected;
  Vaccination? _existing;
  bool _loading = true;
  AsyncError<void>? _loadError;
  bool _saving = false;

  bool get _editing => widget.vaccinationId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.vaccinationId;
    final Vaccination? v;
    try {
      v = id == null ? null : await ref.read(vaccinationsRepositoryProvider).byId(id);
    } on Object catch (e, s) {
      if (mounted) setState(() => _loadError = AsyncError<void>(e, s));
      return;
    }
    if (!mounted) return;
    setState(() {
      _existing = v;
      if (v != null) _date = v.date;
      _product.text = v?.productName ?? '';
      _batch.text = v?.batchNumber ?? '';
      _practice.text = v?.practiceName ?? '';
      _note.text = v?.note ?? '';
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [_product, _batch, _practice, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Vorschläge: vorausgewählte bzw. jetzt empfohlene Impfstoffe.
  List<Vaccine> _suggested(List<SeriesStatus> status) {
    final ids = widget.preselected;
    return ids == null
        ? dueVaccines(status)
        : [
            for (final v in Vaccines.all)
              if (ids.contains(v.id)) v,
          ];
  }

  Future<void> _pickDate(Child child) async {
    final d = await pickDate(
      context,
      ref,
      initial: _date,
      first: child.birthDate,
      past: true,
      help: 'Datum der Impfung',
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save(Child child) async {
    final selected = _selected ?? const {};
    setState(() => _saving = true);
    final existing = _existing;
    if (existing != null) {
      await ref
          .read(vaccinationsRepositoryProvider)
          .save(
            id: existing.id,
            childId: child.id,
            date: _date,
            vaccine: existing.vaccine,
            productName: _product.text,
            batchNumber: _batch.text,
            practiceName: _practice.text,
            note: _note.text,
          );
    } else {
      await ref
          .read(recordVaccinationsProvider)
          .call(
            childId: child.id,
            date: _date,
            vaccines: [
              for (final v in Vaccines.all)
                if (selected.contains(v)) v,
            ],
            practiceName: _practice.text,
            note: _note.text,
            productName: _product.text,
            batchNumber: _batch.text,
            visitId: widget.visitId,
          );
    }
    if (!mounted) return;
    context.pop();
    showSnack(context, existing != null || selected.length == 1 ? 'Impfung gespeichert' : 'Impfungen gespeichert');
  }

  Future<void> _delete() async {
    if (!await confirm(context, title: 'Impfung entfernen?', action: 'Entfernen') || !mounted) return;
    await ref.read(vaccinationsRepositoryProvider).remove(_existing!.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    final status = ref.watch(vaccinationStatusProvider);
    final existing = _existing;
    final suggested = _suggested(status);
    final selected = _selected ??= {...suggested};
    final count = existing != null ? 1 : selected.length;

    Widget tile(Vaccine v) => CheckboxListTile(
      value: selected.contains(v),
      title: Text(v.name),
      subtitle: switch (nextDoseLabel(v, status)) {
        final label? => Text(label),
        null => null,
      },
      secondary: v.glossaryKey == null ? null : GlossaryButton(v.glossaryKey!),
      onChanged: (on) => setState(() => on! ? selected.add(v) : selected.remove(v)),
    );

    final details = [
      if (count == 1) ...[
        TextField(
          controller: _product,
          decoration: const InputDecoration(labelText: 'Handelsname'),
        ),
        const SizedBox(height: Gap.s),
        TextField(
          controller: _batch,
          decoration: const InputDecoration(labelText: 'Chargennummer', suffixIcon: GlossaryButton('charge')),
        ),
        const SizedBox(height: Gap.s),
      ],
      TextField(
        controller: _practice,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Praxis'),
      ),
      const SizedBox(height: Gap.s),
      TextField(
        controller: _note,
        maxLines: 2,
        decoration: const InputDecoration(labelText: 'Notiz'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(existing?.standardVaccine.name ?? 'Impfungen eintragen'),
        actions: [
          if (existing != null)
            IconButton(tooltip: 'Entfernen', onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: _loading || child == null
          ? AsyncGate(state: _loadError ?? const AsyncLoading<void>(), child: const SizedBox.shrink())
          : ListView(
              padding: listPadding(context),
              children: [
                PickerField.date(label: 'Geimpft am', value: _date, onTap: () => _pickDate(child)),
                if (!_editing) ...[
                  const SectionTitle('Impfstoffe'),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final v in suggested) tile(v),
                        ExpansionTile(
                          title: Text(suggested.isEmpty ? 'Impfstoff wählen' : 'Weitere Impfstoffe'),
                          initiallyExpanded: suggested.isEmpty,
                          shape: const Border(),
                          children: [
                            for (final v in Vaccines.all)
                              if (!suggested.contains(v)) tile(v),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.m),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      title: const Text('Weitere Angaben'),
                      subtitle: Text(count == 1 ? 'Handelsname, Charge, Praxis, Notiz' : 'Praxis, Notiz'),
                      shape: const Border(),
                      childrenPadding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
                      children: details,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: Gap.l),
                  ...details,
                ],
              ],
            ),
      bottomNavigationBar: child == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.s, Gap.page, Gap.m),
                child: FilledButton.icon(
                  onPressed: _saving || _loading || count == 0 ? null : () => _save(child),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(count > 1 ? '$count Impfungen speichern' : 'Speichern'),
                ),
              ),
            ),
    );
  }
}
