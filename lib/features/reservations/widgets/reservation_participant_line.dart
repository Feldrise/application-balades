import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// « Les participants »: « Je participe moi-même » when [canBeBooker], then the first and last name of each line, its
/// tariff when the balade has a choice of tariffs. The tariff is set by the counters only.
class ParticipantsFields extends StatelessWidget {
  const ParticipantsFields({super.key, required this.draft, required this.onChanged, this.canBeBooker = true, this.firstNumber = 1});

  final ReservationDraft draft;
  final void Function(int index, {String? firstName, String? lastName, bool? isBooker}) onChanged;

  /// False when the booker is already a participant of the reservation.
  final bool canBeBooker;

  /// The number of the first line, after the participants already in the reservation.
  final int firstNumber;

  @override
  Widget build(BuildContext context) {
    final bookerComes = canBeBooker && draft.participants.first.isBooker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prénom et nom de chacun, pour la liste du guide.', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: Valeurs.espace8),
        if (canBeBooker)
          FocusRing(
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              checkboxScaleFactor: 24 / 18,
              horizontalTitleGap: Valeurs.espace12,
              value: bookerComes,
              onChanged: (value) => onChanged(0, isBooker: value ?? false),
              title: Text('Je participe moi-même', style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        const SizedBox(height: Valeurs.espace8),
        for (final (i, participant) in draft.participants.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Valeurs.espace16),
            child: _NameLine(
              key: ValueKey(participant.key),
              participant: participant,
              title: i == 0 && bookerComes ? 'Vous' : 'Participant ${firstNumber + i}',
              isBooker: i == 0 && bookerComes,
              tariff: draft.hasTariffChoice ? '${participant.priceLabel.toLowerCase()}, ${formatEuros(_amountOf(participant.priceLabel))}' : null,
              onChanged: ({firstName, lastName}) => onChanged(i, firstName: firstName, lastName: lastName),
            ),
          ),
      ],
    );
  }

  double _amountOf(String label) => draft.prices.where((p) => p.label == label).firstOrNull?.amount ?? 0;
}

class _NameLine extends StatefulWidget {
  const _NameLine({super.key, required this.participant, required this.title, required this.isBooker, required this.tariff, required this.onChanged});

  final DraftParticipant participant;
  final String title;

  /// The line of the booker: the browser or the phone may fill in their own name.
  final bool isBooker;
  final String? tariff;
  final void Function({String? firstName, String? lastName}) onChanged;

  @override
  State<_NameLine> createState() => _NameLineState();
}

class _NameLineState extends State<_NameLine> {
  late final _firstName = TextEditingController(text: widget.participant.firstName);
  late final _lastName = TextEditingController(text: widget.participant.lastName);

  @override
  void didUpdateWidget(_NameLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The line can be prefilled after it is built.
    if (_firstName.text != widget.participant.firstName) _firstName.text = widget.participant.firstName;
    if (_lastName.text != widget.participant.lastName) _lastName.text = widget.participant.lastName;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    String? Function(String?) required(String message) =>
        (value) => (value?.trim().isEmpty ?? true) ? message : null;
    final firstName = LabelledField(
      label: 'Prénom',
      controller: _firstName,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: widget.isBooker ? const [AutofillHints.givenName] : null,
      onChanged: (value) => widget.onChanged(firstName: value),
      validator: required('Prénom requis'),
    );
    final lastName = LabelledField(
      label: 'Nom',
      controller: _lastName,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: widget.isBooker ? const [AutofillHints.familyName] : null,
      onChanged: (value) => widget.onChanged(lastName: value),
      validator: required('Nom requis'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: widget.title, style: text.titleMedium),
              if (widget.tariff != null) TextSpan(text: ', ${widget.tariff}'),
            ],
          ),
          style: text.bodyLarge,
        ),
        const SizedBox(height: Valeurs.espace4),
        LayoutBuilder(
          // Side by side, unless a large text leaves no room to read the names
          builder: (context, constraints) => constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 240
              ? Column(
                  children: [
                    firstName,
                    const SizedBox(height: Valeurs.espace12),
                    lastName,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: firstName),
                    const SizedBox(width: Valeurs.espace16),
                    Expanded(child: lastName),
                  ],
                ),
        ),
      ],
    );
  }
}
