import 'package:material_ui/material_ui.dart';

/// Rückfrage vor einer folgenreichen Aktion; `true` nur bei ausdrücklicher Bestätigung.
/// Mit [acknowledge] lässt sie sich erst nach einem Häkchen bestätigen (z. B. bei Sicherheitsrisiken).
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String action,
  String? message,
  String cancel = 'Abbrechen',
  IconData? icon,
  String? acknowledge,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: title,
        action: action,
        message: message,
        cancel: cancel,
        icon: icon,
        acknowledge: acknowledge,
      ),
    ) ??
    false;

class _ConfirmDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.action,
    required this.cancel,
    this.message,
    this.icon,
    this.acknowledge,
  });

  final String title;
  final String action;
  final String cancel;
  final String? message;
  final IconData? icon;
  final String? acknowledge;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _acknowledged = false;

  @override
  Widget build(BuildContext context) {
    final acknowledge = widget.acknowledge;
    return AlertDialog(
      icon: widget.icon == null ? null : Icon(widget.icon),
      title: Text(widget.title),
      content: widget.message == null && acknowledge == null
          ? null
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.message != null) Text(widget.message!),
                  if (acknowledge != null)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _acknowledged,
                      onChanged: (v) => setState(() => _acknowledged = v ?? false),
                      title: Text(acknowledge),
                    ),
                ],
              ),
            ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(widget.cancel)),
        FilledButton(
          onPressed: acknowledge == null || _acknowledged ? () => Navigator.pop(context, true) : null,
          child: Text(widget.action),
        ),
      ],
    );
  }
}

/// Wichtiger Hinweis mit nur einer Taste (z. B. Warnung mit Handlungsbedarf).
Future<void> alert(
  BuildContext context, {
  required String title,
  required String message,
  IconData? icon,
  String action = 'Verstanden',
}) => showDialog<void>(
  context: context,
  builder: (c) => AlertDialog(
    icon: icon == null ? null : Icon(icon, size: 40),
    title: Text(title),
    content: Text(message),
    actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(action))],
  ),
);

/// Kurzen Text bearbeiten (z. B. eine Notiz). Liefert den neuen Text oder `null` bei Abbruch.
Future<String?> editText(BuildContext context, {required String title, required String initial, String? hint}) =>
    showDialog<String>(
      context: context,
      builder: (c) => _EditTextDialog(title: title, initial: initial, hint: hint),
    );

class _EditTextDialog extends StatefulWidget {
  const new({required this.title, required this.initial, this.hint});

  final String title;
  final String initial;
  final String? hint;

  @override
  State<_EditTextDialog> createState() => _EditTextDialogState();
}

class _EditTextDialogState extends State<_EditTextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(hintText: widget.hint),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
      FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Speichern')),
    ],
  );
}
