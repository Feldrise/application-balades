import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// « Les participants »: « Je participe moi-même » when [canBeBooker], then the first and last name of each line, its
/// tariff in a pill when the balade has a choice of tariffs. The tariff is set by the counters only.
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
    final wide = PublicLayout.isWide(context);
    final bookerComes = canBeBooker && draft.participants.first.isBooker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prénom et nom de chacun, pour la liste du guide.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Charte.muted)),
        const SizedBox(height: 8),
        if (canBeBooker)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            value: bookerComes,
            onChanged: (value) => onChanged(0, isBooker: value ?? false),
            title: const Text('Je participe moi-même'),
          ),
        const SizedBox(height: 8),
        for (final (i, participant) in draft.participants.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _NameLine(
              key: ValueKey(participant.key),
              participant: participant,
              title: i == 0 && bookerComes ? 'Vous' : 'Participant ${firstNumber + i}',
              isBooker: i == 0 && bookerComes,
              tariff: draft.hasTariffChoice ? '${participant.priceLabel} · ${formatEuros(_amountOf(participant.priceLabel))}' : null,
              gap: wide ? 14 : 10,
              onChanged: ({firstName, lastName}) => onChanged(i, firstName: firstName, lastName: lastName),
            ),
          ),
      ],
    );
  }

  double _amountOf(String label) => draft.prices.where((p) => p.label == label).firstOrNull?.amount ?? 0;
}

class _NameLine extends StatefulWidget {
  const _NameLine({
    super.key,
    required this.participant,
    required this.title,
    required this.isBooker,
    required this.tariff,
    required this.gap,
    required this.onChanged,
  });

  final DraftParticipant participant;
  final String title;

  /// The line of the booker: the browser or the phone may fill in their own name.
  final bool isBooker;
  final String? tariff;
  final double gap;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(widget.title, style: text.titleSmall),
            if (widget.tariff != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Charte.paleGreen, borderRadius: BorderRadius.circular(99)),
                child: Text(widget.tariff!, style: text.labelSmall?.copyWith(letterSpacing: 0, color: Charte.shadowGreen)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _firstName,
                decoration: const InputDecoration(labelText: 'Prénom'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: widget.isBooker ? const [AutofillHints.givenName] : null,
                onChanged: (value) => widget.onChanged(firstName: value),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Prénom requis' : null,
              ),
            ),
            SizedBox(width: widget.gap),
            Expanded(
              child: TextFormField(
                controller: _lastName,
                decoration: const InputDecoration(labelText: 'Nom'),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: widget.isBooker ? const [AutofillHints.familyName] : null,
                onChanged: (value) => widget.onChanged(lastName: value),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Nom requis' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
