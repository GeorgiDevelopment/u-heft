import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/remove_child.dart';
import 'package:uheft/features/children/data/children_repository.dart';

/// Vorbelegung, z. B. aus einem gescannten Deckblatt.
class ChildPrefill {
  const new({this.firstName, this.lastName, this.birthDate});

  final String? firstName;
  final String? lastName;
  final DateTime? birthDate;
}

const childColors = [0xFFF2C230, 0xFF7FB3D5, 0xFFF1948A, 0xFF82E0AA, 0xFFBB8FCE, 0xFFF8C471];

class ChildFormScreen extends ConsumerStatefulWidget {
  const new({super.key, this.childId, this.prefill});

  final String? childId;
  final ChildPrefill? prefill;

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _weeks = TextEditingController();
  final _days = TextEditingController();
  DateTime? _birth;
  String? _time;
  String? _sex;
  int _color = childColors.first;
  Child? _existing;
  bool _saving = false;
  AsyncError<void>? _loadError;
  bool _vaccinations = AppSettings.vaccinations.defaultValue;

  @override
  void initState() {
    super.initState();
    final pre = widget.prefill;
    _first.text = pre?.firstName ?? '';
    _last.text = pre?.lastName ?? '';
    _birth = pre?.birthDate;
    if (widget.childId != null) _load();
  }

  Future<void> _load() async {
    final Child? loaded;
    try {
      loaded = await ref.read(childrenRepositoryProvider).byId(widget.childId!);
    } on Object catch (e, s) {
      if (mounted) setState(() => _loadError = AsyncError<void>(e, s));
      return;
    }
    final c = loaded;
    if (c == null || !mounted) return;
    setState(() {
      _existing = c;
      _first.text = c.firstName;
      _last.text = c.lastName;
      _birth = c.birthDate;
      _sex = c.sex;
      _color = c.colorValue;
      _weeks.text = c.gestationalWeeks?.toString() ?? '';
      _days.text = c.gestationalDays?.toString() ?? '';
      _time = c.birthTime;
    });
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _weeks, _days]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final today = ref.read(todayProvider);
    final picked = await pickDate(
      context,
      ref,
      initial: _birth,
      first: DateTime.utc(today.year - 18),
      last: today,
      help: 'Geburtsdatum',
    );
    if (picked != null) setState(() => _birth = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_birth == null) {
      showSnack(context, 'Bitte das Geburtsdatum wählen.');
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(childrenRepositoryProvider);
    final weeks = int.tryParse(_weeks.text);
    final days = int.tryParse(_days.text);
    final time = _time;
    final existing = _existing;
    final firstChild = existing == null && (ref.read(childrenProvider).value ?? const []).isEmpty;
    if (existing == null) {
      final child = await repo.create(
        firstName: _first.text,
        lastName: _last.text,
        birthDate: _birth!,
        sex: _sex,
        birthTime: time,
        gestationalWeeks: weeks,
        gestationalDays: days,
        colorValue: _color,
      );
      if (firstChild) {
        await writeBoolSetting(ref, AppSettings.vaccinations, value: _vaccinations);
      }
      await repo.select(child.id);
      if (mounted) context.go(Routes.overview);
    } else {
      await repo.save(
        existing.copyWith(
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          birthDate: _birth,
          sex: Value(_sex),
          birthTime: Value(time),
          gestationalWeeks: Value(weeks),
          gestationalDays: Value(days),
          colorValue: _color,
        ),
      );
      if (mounted) context.pop();
    }
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: '${_existing!.firstName} entfernen?',
      message: 'Alle Einträge zu diesem Kind werden aus der App entfernt.',
      action: 'Entfernen',
    );
    if (!ok) return;
    await ref.read(removeChildProvider).call(_existing!.id);
    if (mounted) context.go(Routes.overview);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.childId != null;
    final firstChild = !editing && (ref.watch(childrenProvider).value ?? const []).isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Kind bearbeiten' : 'Kind anlegen'),
        actions: [
          if (editing && _existing != null)
            IconButton(tooltip: 'Kind entfernen', onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      // Statt des leeren Formulars: Speichern würde sonst das Kind überschreiben.
      body: _loadError != null
          ? AsyncGate(state: _loadError!, child: const SizedBox.shrink())
          : Form(
              key: _form,
              child: ListView(
                padding: listPadding(context),
                children: [
                  TextFormField(
                    controller: _first,
                    textCapitalization: TextCapitalization.words,
                    autofocus: !editing && widget.prefill?.firstName == null,
                    decoration: const InputDecoration(labelText: 'Vorname'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Bitte einen Vornamen eingeben' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _last,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nachname (optional)'),
                  ),
                  const SizedBox(height: 12),
                  PickerField(
                    label: 'Geburtsdatum',
                    value: _birth == null ? null : formatDate(_birth!),
                    icon: Icons.cake_outlined,
                    onTap: _pickBirth,
                  ),
                  const SectionTitle('Geschlecht'),
                  SegmentedButton<String>(
                    emptySelectionAllowed: true,
                    segments: const [
                      ButtonSegment(value: 'f', label: Text('Mädchen')),
                      ButtonSegment(value: 'm', label: Text('Junge')),
                      ButtonSegment(value: 'd', label: Text('Divers')),
                    ],
                    selected: {?_sex},
                    onSelectionChanged: (s) => setState(() => _sex = s.isEmpty ? null : s.first),
                  ),
                  const SectionTitle('Farbe'),
                  Wrap(
                    spacing: 12,
                    children: [
                      for (final c in childColors)
                        Semantics(
                          label: 'Farbe',
                          selected: c == _color,
                          button: true,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => setState(() => _color = c),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(c),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: c == _color ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Angaben zur Geburt (optional)'),
                    subtitle: const Text('Wichtig bei Frühgeborenen für das korrigierte Alter'),
                    children: [
                      PickerField(
                        label: 'Uhrzeit der Geburt',
                        value: _time,
                        icon: Icons.schedule_rounded,
                        onTap: () async {
                          final t = await pickTime(context, initial: _time, help: 'Uhrzeit der Geburt');
                          if (t != null) setState(() => _time = t);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _weeks,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'SSW (Wochen)', hintText: 'z. B. 39'),
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                final n = int.tryParse(v);
                                return (n == null || n < 22 || n > 44) ? '22–44' : null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _days,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: '+ Tage', hintText: '0–6'),
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                final n = int.tryParse(v);
                                return (n == null || n < 0 || n > 6) ? '0–6' : null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                  // Beim ersten Kind einmal fragen, ob Impfungen mitgeführt werden sollen.
                  if (firstChild)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.vaccines_outlined),
                      title: const Text(VaccinationTexts.featureSwitch),
                      subtitle: const Text(VaccinationTexts.featureSwitchHint),
                      value: _vaccinations,
                      onChanged: (v) => setState(() => _vaccinations = v),
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(editing ? 'Speichern' : 'Fertig – Terminplan anzeigen'),
                  ),
                ],
              ),
            ),
    );
  }
}
