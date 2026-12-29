import 'package:balade/core/motion.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A field of a public form: its [label] above, that stays once something is typed, the field, then its [help]. An error
/// takes the place of the help, with its icon; it shows when the form is sent and leaves as soon as it is corrected.
class LabelledField extends StatelessWidget {
  const LabelledField({
    super.key,
    required this.label,
    this.controller,
    this.help,
    this.hint,
    this.icon,
    this.suffix,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.autocorrect = true,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.labelColor = Valeurs.couleurEncre,
    this.errorColor = Valeurs.couleurErreur,
  });

  final String label;
  final TextEditingController? controller;
  final String? help;

  /// An example in the field, never in place of its [label].
  final String? hint;
  final IconData? icon;
  final String? suffix;
  final bool enabled;
  final int maxLines;

  /// The most characters it takes, counted under it when it has several lines.
  final int? maxLength;
  final bool autocorrect;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The colours of the words around the field, white on the green of the footer.
  final Color labelColor;
  final Color errorColor;

  /// Brings [words] back to the edge of the field: Material sets them on the text typed inside.
  static Widget _underTheField(Widget words) => Transform.translate(offset: const Offset(-Valeurs.espace16 - 4, 0), child: words);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field itself carries its name for screen readers
        ExcludeSemantics(
          child: Text(label, style: text.titleMedium?.copyWith(color: labelColor)),
        ),
        const SizedBox(height: Valeurs.espace4),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            autocorrect: autocorrect,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            // Reached, the field shows with its name above and what is told under it, clear of the bar at the bottom of a phone
            scrollPadding: EdgeInsets.fromLTRB(20, MediaQuery.textScalerOf(context).scale(48), 20, MediaQuery.textScalerOf(context).scale(104)),
            style: text.bodyLarge,
            decoration: InputDecoration(
              hintText: hint,
              helper: help == null ? null : _underTheField(Text(help!, style: text.bodySmall)),
              prefixIcon: icon == null ? null : Icon(icon, color: Valeurs.couleurTexteSecond),
              suffixText: suffix,
              counterText: maxLines == 1 ? '' : null,
            ),
            errorBuilder: (context, message) => _underTheField(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.circleAlert, color: errorColor),
                  const SizedBox(width: Valeurs.espace8),
                  Expanded(
                    child: Text(
                      message,
                      style: text.bodySmall?.copyWith(color: errorColor, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Checks the form under [key]; what is missing is told under its field, and the focus goes to the first one, reading
/// down the page.
bool validateOrFocus(GlobalKey<FormState> key) {
  final wrong = key.currentState!.validateGranularly().map((field) => field.context).toList();
  if (wrong.isEmpty) return true;
  Offset place(BuildContext context) => (context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero);
  wrong.sort((a, b) {
    final down = place(a).dy.compareTo(place(b).dy);
    return down != 0 ? down : place(a).dx.compareTo(place(b).dx);
  });

  EditableText? field;
  void visit(Element element) {
    if (field != null) return;
    if (element.widget case final EditableText editable) {
      field = editable;
    } else {
      element.visitChildren(visit);
    }
  }

  wrong.first.visitChildElements(visit);
  field?.focusNode.requestFocus();
  Scrollable.ensureVisible(wrong.first, alignment: 0.3, duration: gestureDuration(wrong.first));
  return false;
}
