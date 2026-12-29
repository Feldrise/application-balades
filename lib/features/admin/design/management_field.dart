import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:date_field/date_field.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The name of a field of the Espace guide, above it: it stays once the field is filled. [child] is the field itself, of
/// any kind (text, date, choice), without a label of its own.
class ManagementField extends StatelessWidget {
  const ManagementField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field itself carries its name for screen readers
        ExcludeSemantics(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        const SizedBox(height: Valeurs.espace4),
        Semantics(label: label, child: child),
      ],
    );
  }
}

/// The search of a list, with its magnifier.
class ManagementSearchField extends StatelessWidget {
  const ManagementSearchField({super.key, required this.label, this.controller, this.onChanged});

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ManagementField(
      label: label,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: const InputDecoration(prefixIcon: Icon(LucideIcons.search, color: Valeurs.couleurTexteSecond)),
      ),
    );
  }
}

/// A date, with its time when there is one to choose: picked in a calendar, cleared with a cross. Given another [key],
/// it starts again from its [initialValue].
class ManagementDateField extends StatefulWidget {
  const ManagementDateField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.withTime = true,
    this.dateFormat,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime? initialValue;
  final ValueChanged<DateTime?> onChanged;
  final bool withTime;

  /// « samedi 23 janvier 2027 à 14:00 » by default.
  final DateFormat? dateFormat;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<ManagementDateField> createState() => _ManagementDateFieldState();
}

class _ManagementDateFieldState extends State<ManagementDateField> {
  late DateTime? _value = widget.initialValue;

  void _set(DateTime? value) {
    setState(() => _value = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) => ManagementField(
    label: widget.label,
    child: DateTimeFormField(
      key: ValueKey(_value),
      initialValue: _value,
      dateFormat: widget.dateFormat ?? DateFormat('EEEE d MMMM yyyy à HH:mm', 'fr_FR'),
      mode: widget.withTime ? DateTimeFieldPickerMode.dateAndTime : DateTimeFieldPickerMode.date,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      // The cross of the package has no name
      canClear: false,
      decoration: InputDecoration(
        suffixIcon: _value == null ? const Icon(LucideIcons.calendarDays) : IconButton(tooltip: 'Effacer la date', onPressed: () => _set(null), icon: const Icon(LucideIcons.x)),
      ),
      onChanged: _set,
    ),
  );
}
