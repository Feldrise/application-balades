import 'package:balade/core/motion.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/booking_panel.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/add_participants_provider.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/reservation_counters.dart';
import 'package:balade/features/reservations/widgets/reservation_participant_line.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The page where a reservation of [ramble] lands once saved.
String bookedLocation(int rambleId) => '/balades/$rambleId/reservee';

const _waitingListNotice =
    'Il n\'y a pas assez de places pour vous tous : toute la réservation passe en liste d\'attente, et passera en entier dès que la place le permettra.';

/// « Qui vient ? », the booking page of a balade `/balades/:id/reserver`: how many per tariff, the participants, the
/// contact, how it goes, with the recap on the right on desktop and a bar at the bottom on a phone.
///
/// A signed-in booker who already has a reservation of the balade adds participants to it here: the API allows one
/// reservation per person and per balade, and the login asked to add them comes back to this page.
class ReserveRamblePage extends ConsumerWidget {
  const ReserveRamblePage({super.key, required this.rambleId});

  final int rambleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ramble = ref.watch(reservationRambleProvider(rambleId));
    final authed = ref.watch(authenticationProvider);

    return ramble.when(
      loading: () => const TunnelPage(children: [PublicLoading()]),
      error: (error, _) =>
          _Closed(message: rambleLoadErrorMessage(error), onRetry: error is RambleNotFound ? null : () => ref.invalidate(reservationRambleProvider(rambleId))),
      data: (ramble) {
        if (!canReserve(ramble)) return const _Closed(message: 'Cette balade n\'est plus ouverte à la réservation.');
        if (authed == null) return _BookingForm(ramble: ramble);

        final existing = ref.watch(userReservationsProvider);
        if (existing.isLoading) return const TunnelPage(children: [PublicLoading()]);
        final mine = existing.valueOrNull?.where((r) => r.rambleId == ramble.id && r.status != 'cancelled').firstOrNull;
        return mine == null ? _BookingForm(ramble: ramble) : _AddParticipantsForm(ramble: ramble, reservation: mine);
      },
    );
  }
}

/// The balade cannot be booked, or could not be loaded.
class _Closed extends StatelessWidget {
  const _Closed({required this.message, this.onRetry});

  final String message;

  /// Loading the balade again, when it failed for another reason than a missing balade.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => TunnelPage(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: BackLink(label: 'Retour au programme', onTap: () => context.go('/balades')),
      ),
      const SizedBox(height: Valeurs.espace8),
      Message(
        message,
        kind: onRetry == null ? MessageKind.warning : MessageKind.error,
        action: onRetry == null ? null : OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
      ),
    ],
  );
}

/// The reservation of a visitor, or of a booker without reservation of this balade yet.
class _BookingForm extends ConsumerStatefulWidget {
  const _BookingForm({required this.ramble});

  final Ramble ramble;

  @override
  ConsumerState<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<_BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _errorKey = GlobalKey();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  Ramble get _ramble => widget.ramble;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authenticationProvider)?.user;
    if (user == null) return;
    _email.text = user.email;
    final firstName = user.profile?.firstName;
    final lastName = user.profile?.lastName;
    if (firstName != null && lastName != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(reservationFormProvider(_ramble).notifier).prefill(firstName: firstName, lastName: lastName);
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateOrFocus(_formKey)) return;

    final notifier = ref.read(reservationFormProvider(_ramble).notifier);
    await notifier.submit(contactEmail: _email.text, contactPhone: _phone.text);
    if (!mounted) return;

    final form = ref.read(reservationFormProvider(_ramble));
    if (form.existingReservationId != null) return _goToExistingReservation(form.existingReservationId!);
    final created = form.created;
    if (created != null) return context.go(bookedLocation(_ramble.id), extra: created);
    if (form.error != null) bringIntoView(_errorKey, alignment: 0.5);
  }

  /// The booker already has a reservation of this balade: they add their participants to it, once signed in.
  void _goToExistingReservation(int reservationId) {
    final authed = ref.read(authenticationProvider);
    final email = _email.text.trim();
    final messenger = ScaffoldMessenger.of(context);

    if (authed != null && authed.user.email.toLowerCase() == email.toLowerCase()) {
      showBriefMessage(messenger, 'Vous avez déjà une réservation pour cette balade : ajoutez-y vos participants.');
      context.go('/mes-reservations/$reservationId');
    } else {
      showBriefMessage(messenger, 'Vous avez déjà une réservation pour cette balade : connectez-vous pour y ajouter vos participants.');
      context.go(Uri(path: '/connexion', queryParameters: {'email': email, 'redirection': reserveLocation(_ramble)}).toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final form = ref.watch(reservationFormProvider(_ramble));
    final notifier = ref.read(reservationFormProvider(_ramble).notifier);
    final draft = form.draft;
    final waiting = draft.goesToWaitingList;
    final onPressed = form.isSubmitting ? null : _submit;
    const gap = SizedBox(height: Valeurs.espace24);

    final main = <Widget>[
      _Block('Combien êtes-vous\u00a0?', [
        DraftCounters(draft: draft, onIncrement: notifier.increment, onDecrement: notifier.decrement),
        _PlacesHint(ramble: _ramble, draft: draft),
      ]),
      gap,
      if (waiting) ...[const Message(_waitingListNotice, kind: MessageKind.warning), gap],
      _Block('Les participants', [
        ParticipantsFields(
          draft: draft,
          onChanged: (i, {firstName, lastName, isBooker}) => notifier.updateParticipant(i, firstName: firstName, lastName: lastName, isBooker: isBooker),
        ),
      ]),
      gap,
      _Block('Vos coordonnées', [
        LabelledField(
          label: 'Votre email',
          controller: _email,
          help: 'Pour la confirmation et le rappel. Les participants n\'ont pas besoin d\'email.',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: (value) {
            final email = value?.trim() ?? '';
            if (email.isEmpty) return 'Email requis';
            if (!RegExp(r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$').hasMatch(email)) return 'Veuillez entrer une adresse e-mail valide.';
            return null;
          },
        ),
        const SizedBox(height: Valeurs.espace16),
        LabelledField(
          label: 'Téléphone (facultatif)',
          controller: _phone,
          help: 'Le guide vous appelle en cas d\'imprévu.',
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          textInputAction: TextInputAction.done,
        ),
      ]),
      gap,
      _Block('Comment ça se passe', [
        StepsTimeline(
          steps: bookingSteps(
            rambleDate: _ramble.localDate,
            pays: _ramble.paymentEnabled,
            meetingPoint: meetingPointOf(_ramble),
            guides: _ramble.guides,
            now: ref.watch(reservationClockProvider)(),
            bookedToday: true,
            toBook: true,
          ),
        ),
      ]),
      if (form.error != null) ...[gap, Message(form.error!, key: _errorKey, kind: MessageKind.error)],
    ];

    final title = waiting ? 'Liste d\'attente' : 'Réserver';
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: TunnelPage(
          title: 'Qui vient\u00a0?',
          bottomBar: wide
              ? null
              : PublicBottomBar(
                  amount: formatCents(draft.estimatedAmountCents),
                  caption: 'estimé, rien à payer aujourd\'hui',
                  button: CallToActionButton(label: form.isSubmitting ? 'En cours…' : title, onPressed: onPressed),
                ),
          children: [
            _BackToRamble(label: _ramble.title, location: '/balades/${_ramble.id}'),
            const PageHeading(title: 'Qui vient\u00a0?'),
            gap,
            PublicColumns(
              content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: main),
              aside: _Recap(
                ramble: _ramble,
                draft: draft,
                button: CallToActionButton(
                  label: form.isSubmitting ? 'Réservation en cours…' : '$title pour ${peopleCount(draft.total)}',
                  expand: true,
                  onPressed: onPressed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackToRamble extends StatelessWidget {
  const _BackToRamble({required this.label, required this.location});

  final String label;
  final String location;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: BackLink(label: label, onTap: () => context.go(location)),
  );
}

/// A part of the form, in its white block.
class _Block extends StatelessWidget {
  const _Block(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PublicBlock(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: title),
        const SizedBox(height: Valeurs.espace12),
        ...children,
      ],
    ),
  );
}

/// The places left and the most per reservation, under the counters: why « plus » stops.
class _PlacesHint extends StatelessWidget {
  const _PlacesHint({required this.ramble, required this.draft});

  final Ramble ramble;
  final ReservationDraft draft;

  @override
  Widget build(BuildContext context) {
    final left = ramble.placesLeft;
    final most = '${peopleCount(draft.maxParticipants)} au plus par réservation.';
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace8),
      child: Text(
        left == null ? most : (left <= 0 ? 'Complet : votre réservation passera en liste d\'attente. $most' : '${ramble.placesText}. $most'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// The ticket of the reservation being made: the balade, the places chosen per tariff, the estimated total and, on
/// desktop, the call; on a phone, the call is always in sight in the bar at the bottom.
class _Recap extends StatelessWidget {
  const _Recap({required this.ramble, required this.draft, required this.button, this.caption});

  final Ramble ramble;
  final ReservationDraft draft;
  final Widget button;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final participant in draft.participants) {
      counts[participant.priceLabel] = (counts[participant.priceLabel] ?? 0) + 1;
    }
    return Ticket(
      top: TicketRamble(title: ramble.title, date: ramble.localDate, place: ramble.location?.trim(), ramble: ramble),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: label, value: count) in counts.entries)
            AmountLine(
              label: '$count × ${draft.hasTariffChoice ? label : (count > 1 ? 'personnes' : 'personne')}',
              amount: formatCents(count * ((draft.prices.where((p) => p.label == label).firstOrNull?.amount ?? 0) * 100).round()),
            ),
          AmountLine(label: 'Total estimé', amount: formatCents(draft.estimatedAmountCents), strong: true),
          if (PublicLayout.isWide(context)) ...[const SizedBox(height: Valeurs.espace16), button],
          const SizedBox(height: Valeurs.espace12),
          Text(
            caption ?? nothingToPayToday(pays: ramble.paymentEnabled, rambleDate: ramble.date, full: ramble.isFull),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// A booker adds participants to their reservation of the balade, all of them or none.
class _AddParticipantsForm extends ConsumerStatefulWidget {
  const _AddParticipantsForm({required this.ramble, required this.reservation});

  final Ramble ramble;
  final Reservation reservation;

  @override
  ConsumerState<_AddParticipantsForm> createState() => _AddParticipantsFormState();
}

class _AddParticipantsFormState extends ConsumerState<_AddParticipantsForm> {
  final _formKey = GlobalKey<FormState>();
  final _errorKey = GlobalKey();

  Reservation get _reservation => widget.reservation;

  AutoDisposeStateNotifierProvider<AddParticipantsNotifier, ParticipantsAddition> get _addition =>
      addParticipantsProvider((ramble: widget.ramble, reservation: _reservation));

  Future<void> _submit() async {
    if (!validateOrFocus(_formKey)) return;
    final count = ref.read(_addition).draft.total;
    final added = await ref.read(_addition.notifier).submit();
    if (!mounted) return;
    if (added == null) {
      if (ref.read(_addition).error != null) bringIntoView(_errorKey, alignment: 0.5);
      return;
    }

    final done = count > 1 ? 'Participants ajoutés' : 'Participant ajouté';
    showBriefMessage(ScaffoldMessenger.of(context), added.paymentUnavailable ? '$done. $kPaymentUnavailableMessage' : done);
    // Added to a confirmed reservation, the participants' tariffs are paid right away.
    if (added.payment != null) {
      context.go(reservationPaymentLocation(_reservation.id), extra: added.payment);
    } else {
      context.go('/mes-reservations/${_reservation.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final addition = ref.watch(_addition);
    final notifier = ref.read(_addition.notifier);
    final draft = addition.draft;
    final placesLeft = addition.placesLeft;
    final count = _reservation.participants.length;
    final canBeBooker = !_reservation.participants.any((p) => p.isBooker);
    final onPressed = addition.isSubmitting || addition.doesNotFit ? null : _submit;
    final label = 'Ajouter ${participantsCount(draft.total)}';
    // Added to a confirmed reservation paid online, the participants' tariffs are paid right away.
    final paysNow = _reservation.status == 'confirmed' && widget.ramble.paymentEnabled;

    const gap = SizedBox(height: Valeurs.espace24);

    final main = <Widget>[
      Message('Votre réservation compte déjà ${participantsCount(count)}. Ajoutez ici ceux qui viennent en plus.'),
      gap,
      if (addition.full)
        Message(
          addition.room <= 0
              ? 'Votre réservation compte déjà le nombre maximum de participants pour cette balade.'
              : 'Il ne reste plus de place sur cette balade : aucun participant ne peut être ajouté.',
          kind: MessageKind.warning,
        )
      else ...[
        _Block('Combien êtes-vous en plus\u00a0?', [DraftCounters(draft: draft, onIncrement: notifier.increment, onDecrement: notifier.decrement)]),
        gap,
        if (addition.doesNotFit) ...[
          Message(
            'Il ne reste que ${peopleCount(placesLeft!).replaceAll('personne', 'place')} sur cette balade : l\'ajout doit tenir entièrement dans les places restantes.',
            kind: MessageKind.warning,
          ),
          gap,
        ],
        _Block('Les participants', [
          ParticipantsFields(
            draft: draft,
            canBeBooker: canBeBooker,
            firstNumber: count + 1,
            onChanged: (i, {firstName, lastName, isBooker}) => notifier.updateParticipant(i, firstName: firstName, lastName: lastName, isBooker: isBooker),
          ),
        ]),
        if (_reservation.status == 'waiting_list') ...[
          gap,
          const Message('Votre réservation est en liste d\'attente : les participants ajoutés y restent avec elle.', kind: MessageKind.warning),
        ] else if (_reservation.status == 'confirmed') ...[
          gap,
          Message(
            widget.ramble.paymentEnabled
                ? 'Votre réservation est confirmée : les participants ajoutés le sont aussi, et leurs tarifs sont à payer tout de suite.'
                : 'Votre réservation est confirmée : les participants ajoutés le sont aussi.',
          ),
        ],
      ],
      if (addition.error != null) ...[gap, Message(addition.error!, key: _errorKey, kind: MessageKind.error)],
    ];

    return Form(
      key: _formKey,
      child: TunnelPage(
        title: 'Qui s\'ajoute\u00a0?',
        bottomBar: wide || addition.full
            ? null
            : PublicBottomBar(
                amount: formatCents(draft.estimatedAmountCents),
                caption: paysNow ? 'à payer tout de suite' : 'estimé, rien à payer aujourd\'hui',
                button: CallToActionButton(label: label, onPressed: onPressed),
              ),
        children: [
          _BackToRamble(label: 'Ma réservation', location: '/mes-reservations/${_reservation.id}'),
          const PageHeading(title: 'Qui s\'ajoute\u00a0?'),
          gap,
          PublicColumns(
            content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: main),
            aside: _Recap(
              ramble: widget.ramble,
              draft: draft,
              caption: paysNow ? 'À payer tout de suite, par carte ou bon cadeau.' : nothingToPayForAddition(pays: widget.ramble.paymentEnabled),
              button: CallToActionButton(label: label, expand: true, onPressed: addition.full ? null : onPressed),
            ),
          ),
        ],
      ),
    );
  }
}
