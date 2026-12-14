import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/catalog/form_catalog.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/examination/application/exam_form.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/examination/presentation/widgets/exam_checklist.dart';

class ExamEditScreen extends ConsumerStatefulWidget {
  const new({required this.examId, super.key});

  final String examId;

  @override
  ConsumerState<ExamEditScreen> createState() => _ExamEditScreenState();
}

class _ExamEditScreenState extends ConsumerState<ExamEditScreen> {
  late final ExamDefinition def = examDefinition(widget.examId);
  late final List<FormSection> sections = visibleForm(widget.examId);
  final _practice = TextEditingController();
  final _findingsText = TextEditingController();
  final _measuresText = TextEditingController();
  final _history = TextEditingController();
  final _missingVacc = TextEditingController();
  final _remarks = TextEditingController();
  final _weight = TextEditingController();
  final _length = TextEditingController();
  final _head = TextEditingController();

  Measurement? _measurement;
  DateTime? _performed;
  DateTime? _nextVaccination;
  bool _declined = false;
  bool? _noFindings;
  bool? _development;
  bool? _vaccination;
  bool? _vitaminK;
  Map<String, Object?> _values = {};
  bool _loading = true;
  AsyncError<void>? _loadError;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateRange? get _tolerance =>
      ref.read(scheduleProvider).where((e) => e.definition.id == widget.examId).firstOrNull?.tolerance;

  Future<void> _load() async {
    final child = ref.read(currentChildProvider);
    if (child == null) return;
    final StoredExam stored;
    try {
      stored = await ref
          .read(loadExamFormProvider)
          .call(childId: child.id, def: def, today: ref.read(todayProvider), tolerance: _tolerance);
    } on Object catch (e, s) {
      if (mounted) setState(() => _loadError = AsyncError<void>(e, s));
      return;
    }
    if (!mounted) return;
    final f = stored.form;
    setState(() {
      _measurement = stored.measurement;
      _values = Map.of(f.findings);
      _performed = f.performedDate;
      _declined = f.declined;
      _noFindings = f.noFindings;
      _development = f.development;
      _vaccination = f.vaccinationComplete;
      _vitaminK = f.vitaminK;
      _nextVaccination = f.nextVaccination;
      _practice.text = f.practice;
      _findingsText.text = f.findingsText;
      _measuresText.text = f.measuresText;
      _history.text = f.history;
      _missingVacc.text = f.missingVaccinations;
      _remarks.text = f.remarks;
      _weight.text = f.weight;
      _length.text = f.length;
      _head.text = f.head;
      _loading = false;
    });
  }

  ExamFormData get _form => ExamFormData(
    performedDate: _performed,
    declined: _declined,
    practice: _practice.text,
    noFindings: _noFindings,
    findingsText: _findingsText.text,
    measuresText: _measuresText.text,
    history: _history.text,
    development: _development,
    vaccinationComplete: _vaccination,
    missingVaccinations: _missingVacc.text,
    vitaminK: _vitaminK,
    nextVaccination: _nextVaccination,
    remarks: _remarks.text,
    weight: _weight.text,
    length: _length.text,
    head: _head.text,
    findings: _values,
  );

  @override
  void dispose() {
    for (final c in [
      _practice,
      _findingsText,
      _measuresText,
      _history,
      _missingVacc,
      _remarks,
      _weight,
      _length,
      _head,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _touch(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Future<void> _save() async {
    final form = _form;
    final error = form.validationError(def);
    if (error != null) {
      showSnack(context, error);
      return;
    }
    final child = ref.read(currentChildProvider);
    if (child == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(saveExaminationProvider).call(childId: child.id, def: def, form: form, measurement: _measurement);
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Speichern hat nicht geklappt – es wurde nichts verändert.');
      }
      return;
    }
    if (!mounted) return;
    _dirty = false;
    context.pop();
    showSnack(context, '${def.title} gespeichert');
  }

  Future<bool> _confirmDiscard() =>
      confirm(context, title: 'Änderungen verwerfen?', action: 'Verwerfen', cancel: 'Weiter bearbeiten');

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          _dirty = false;
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('${def.title} eintragen')),
        body: _loading || child == null
            ? AsyncGate(state: _loadError ?? const AsyncLoading<void>(), child: const SizedBox.shrink())
            : ListView(
                padding: listPadding(context),
                children: [
                  // Reihenfolge wie auf der Ergebnisseite des Hefts: Körpermaße, dann Gesamtergebnis.
                  ..._basics(child),
                  if (def.results.hasMeasurements) ..._measurements(),
                  if (def.hasOverallResult) ..._overall(),
                  ..._facts(),
                  if (sections.isNotEmpty)
                    ExamChecklist(
                      sections: sections,
                      values: _values,
                      firstDate: child.birthDate,
                      onChanged: () => _touch(() {}),
                    ),
                  const SectionTitle('Bemerkungen'),
                  TextField(
                    controller: _remarks,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Bemerkungen aus dem Heft oder eigene Notizen'),
                    onChanged: (_) => _dirty = true,
                  ),
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: _saving || _loading ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Speichern'),
            ),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _pickDate(DateTime? initial, Child child, {bool past = false}) =>
      pickDate(context, ref, initial: initial, first: child.birthDate, past: past);

  List<Widget> _basics(Child child) => [
    const SectionTitle('Termin'),
    PickerField.date(
      label: 'Datum der Untersuchung',
      value: _performed,
      onTap: () async {
        // Ohne Datum im Zeitraum der Untersuchung starten statt bei „heute“.
        final tolerance = _tolerance;
        final start = tolerance == null || ref.read(todayProvider).isBefore(tolerance.last) ? null : tolerance.last;
        final d = await _pickDate(_performed ?? start, child, past: true);
        if (d != null) _touch(() => _performed = d);
      },
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _practice,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(labelText: def.kind == ExamKind.dental ? 'Zahnarztpraxis' : 'Praxis / Klinik'),
      onChanged: (_) => _dirty = true,
    ),
    if (def.isScreening)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Eltern wünschten keine Untersuchung'),
        value: _declined,
        onChanged: (v) => _touch(() => _declined = v),
      ),
  ];

  List<Widget> _overall() => [
    const SectionTitle('Gesamtergebnis'),
    SegmentedButton<bool>(
      emptySelectionAllowed: true,
      segments: const [
        ButtonSegment(value: true, icon: Icon(Icons.check_circle_outline), label: Text('Keine Auffälligkeiten')),
        ButtonSegment(value: false, icon: Icon(Icons.visibility_outlined), label: Text('Auffälligkeiten')),
      ],
      selected: {?_noFindings},
      onSelectionChanged: (s) => _touch(() => _noFindings = s.isEmpty ? null : s.first),
    ),
    if (_noFindings == false) ...[
      const SizedBox(height: 12),
      TextField(
        controller: _findingsText,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Auffälligkeiten zur Beobachtung'),
        onChanged: (_) => _dirty = true,
      ),
    ],
    const SizedBox(height: 12),
    TextField(
      controller: _measuresText,
      maxLines: 2,
      decoration: const InputDecoration(labelText: 'Weitere Maßnahmen vereinbart (optional)'),
      onChanged: (_) => _dirty = true,
    ),
    if (def.kind == ExamKind.pediatric && def.id != 'U1') ...[
      const SizedBox(height: 12),
      TextField(
        controller: _history,
        maxLines: 2,
        decoration: const InputDecoration(labelText: 'Relevante anamnestische Ergebnisse (optional)'),
        onChanged: (_) => _dirty = true,
      ),
    ],
  ];

  List<Widget> _measurements() {
    final r = def.results;
    final m = _form.measurements(def);
    final bmi = bmiOf(m.weightG, m.lengthMm);
    Widget field(TextEditingController c, String label, String suffix) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        onChanged: (_) => _touch(() {}),
      ),
    );
    return [
      const SectionTitle('Körpermaße'),
      Row(
        children: [
          if (r.weight) field(_weight, 'Gewicht', r.weightInKg ? 'kg' : 'g'),
          if (r.weight && r.length) const SizedBox(width: 8),
          if (r.length) field(_length, 'Größe', 'cm'),
          if (r.headCircumference) ...[const SizedBox(width: 8), field(_head, 'Kopf', 'cm')],
        ],
      ),
      if (r.bmi && bmi != null)
        Padding(padding: const EdgeInsets.only(top: 8, left: 4), child: Text('BMI: ${formatBmi(bmi)}')),
    ];
  }

  Widget _yesNo(String label, bool? value, ValueChanged<bool?> onChanged) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
        SegmentedButton<bool>(
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Ja')),
            ButtonSegment(value: false, label: Text('Nein')),
          ],
          selected: {?value},
          onSelectionChanged: (s) => _touch(() => onChanged(s.isEmpty ? null : s.first)),
        ),
      ],
    ),
  );

  List<Widget> _facts() {
    final r = def.results;
    final child = ref.read(currentChildProvider)!;
    return [
      if (r.developmentAssessment || r.vaccinationCheck || r.vitaminK) const SectionTitle('Weitere Ergebnisse'),
      if (r.developmentAssessment) _yesNo('Entwicklung altersgemäß', _development, (v) => _development = v),
      if (r.vitaminK) _yesNo('Vitamin-K-Prophylaxe gegeben', _vitaminK, (v) => _vitaminK = v),
      if (r.vaccinationCheck) ...[
        _yesNo('Impfstatus vollständig', _vaccination, (v) => _vaccination = v),
        if (_vaccination == false)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              controller: _missingVacc,
              decoration: const InputDecoration(labelText: 'Fehlende Impfungen'),
              onChanged: (_) => _dirty = true,
            ),
          ),
        const SizedBox(height: 12),
        PickerField(
          label: '${VaccinationTexts.heftNextAppointment} (optional)',
          value: _nextVaccination == null ? null : formatDate(_nextVaccination!),
          icon: Icons.vaccines_outlined,
          onTap: () async {
            final d = await _pickDate(_nextVaccination, child);
            if (d != null) _touch(() => _nextVaccination = d);
          },
        ),
      ],
    ];
  }
}
