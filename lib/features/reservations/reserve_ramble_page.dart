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
import 'package:balade/themes/charte.dart';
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
      loading: () => const _Loading(),
      error: (error, _) => _Closed(
        rambleId: rambleId,
        message: rambleLoadErrorMessage(error),
        onRetry: error is RambleNotFound ? null : () => ref.invalidate(reservationRambleProvider(rambleId)),
      ),
      data: (ramble) {
        if (!canReserve(ramble)) return _Closed(rambleId: rambleId, message: 'Cette balade n\'est plus ouverte à la réservation.');
        if (authed == null) return _BookingForm(ramble: ramble);

        final existing = ref.watch(userReservationsProvider);
        if (existing.isLoading) return const _Loading();
        final mine = existing.valueOrNull?.where((r) => r.rambleId == ramble.id && r.status != 'cancelled').firstOrNull;
        return mine == null ? _BookingForm(ramble: ramble) : _AddParticipantsForm(ramble: ramble, reservation: mine);
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const TunnelPage(
    children: [SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))],
  );
}

class _Closed extends StatelessWidget {
  const _Closed({required this.rambleId, required this.message, this.onRetry});

  final int rambleId;
  final String message;

  /// Loading the balade again, when it failed for another reason than a missing balade.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => TunnelPage(
    children: [
      BackLink(label: 'Retour au programme', onTap: () => context.go('/balades')),
      Text(message, style: Theme.of(context).textTheme.titleLarge),
      if (onRetry != null) ...[
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ),
      ],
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
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Il manque un prénom, un nom ou l\'email.')));
      return;
    }

    final notifier = ref.read(reservationFormProvider(_ramble).notifier);
    await notifier.submit(contactEmail: _email.text, contactPhone: _phone.text);
    if (!mounted) return;

    final form = ref.read(reservationFormProvider(_ramble));
    if (form.existingReservationId != null) return _goToExistingReservation(form.existingReservationId!);
    final created = form.created;
    if (created != null) return context.go(bookedLocation(_ramble.id), extra: created);
    if (form.error != null) _showError(_errorKey);
  }

  /// The booker already has a reservation of this balade: they add their participants to it, once signed in.
  void _goToExistingReservation(int reservationId) {
    final authed = ref.read(authenticationProvider);
    final email = _email.text.trim();
    final messenger = ScaffoldMessenger.of(context);

    if (authed != null && authed.user.email.toLowerCase() == email.toLowerCase()) {
      messenger.showSnackBar(const SnackBar(content: Text('Vous avez déjà une réservation pour cette balade : ajoutez-y vos participants.')));
      context.go('/mes-reservations/$reservationId');
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Vous avez déjà une réservation pour cette balade : connectez-vous pour y ajouter vos participants.')),
      );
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

    final main = <Widget>[
      if (!wide) ...[_RambleStrip(ramble: _ramble), const SizedBox(height: 28)],
      const BlockTitle('Combien êtes-vous\u00a0?'),
      DraftCounters(draft: draft, onIncrement: notifier.increment, onDecrement: notifier.decrement),
      ..._placesHint(context, _ramble, draft),
      const SizedBox(height: 32),
      const BlockTitle('Les participants'),
      ParticipantsFields(
        draft: draft,
        onChanged: (i, {firstName, lastName, isBooker}) => notifier.updateParticipant(i, firstName: firstName, lastName: lastName, isBooker: isBooker),
      ),
      const SizedBox(height: 18),
      const BlockTitle('Vos coordonnées'),
      TextFormField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
          labelText: 'Votre email',
          helperText: 'Pour la confirmation et le rappel. Les participants n\'ont pas besoin d\'email.',
          helperMaxLines: 3,
        ),
        validator: (value) {
          final email = value?.trim() ?? '';
          if (email.isEmpty) return 'Email requis';
          if (!RegExp(r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$').hasMatch(email)) return 'Veuillez entrer une adresse e-mail valide.';
          return null;
        },
      ),
      const SizedBox(height: 14),
      TextFormField(
        controller: _phone,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(labelText: 'Téléphone (facultatif)', helperText: 'Le guide vous appelle en cas d\'imprévu.', helperMaxLines: 3),
      ),
      const SizedBox(height: 32),
      if (waiting) ...[const TunnelNotice(_waitingListNotice, kind: NoticeKind.warning), const SizedBox(height: 24)],
      const BlockTitle('Comment ça se passe'),
      StepsTimeline(
        steps: bookingSteps(
          rambleDate: _ramble.localDate,
          pays: _ramble.paymentEnabled,
          meetingPoint: meetingPointOf(_ramble),
          guides: _ramble.guides,
          now: ref.watch(reservationClockProvider)(),
          bookedToday: true,
        ),
        current: 0,
      ),
      if (form.error != null) ...[const SizedBox(height: 24), TunnelNotice(form.error!, key: _errorKey, kind: NoticeKind.error)],
    ];

    final title = waiting ? 'Liste d\'attente' : 'Réserver';
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: TunnelPage(
          title: 'Qui vient\u00a0?',
          bottomBar: wide
              ? null
              : _BottomBar(
                  amount: formatCents(draft.estimatedAmountCents),
                  caption: 'estimé, rien à payer aujourd\'hui',
                  button: CallToActionButton(label: title, onPressed: onPressed),
                ),
          children: [
            BackLink(label: wide ? _ramble.title : 'Retour à la balade', onTap: () => context.go('/balades/${_ramble.id}')),
            const TunnelTitle(title: 'Qui vient\u00a0?'),
            SizedBox(height: wide ? 32 : 20),
            if (wide)
              TwoColumns(
                main: main,
                aside: _Recap(
                  ramble: _ramble,
                  draft: draft,
                  button: CallToActionButton(label: '$title pour ${peopleCount(draft.total)}', expand: true, onPressed: onPressed),
                ),
              )
            else
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: main),
          ],
        ),
      ),
    );
  }
}

/// Brings the error notice under [key] into view once it is laid out: on a phone, the call to book sits in the bar at
/// the bottom, far from the end of the form where the notice shows.
void _showError(GlobalKey key) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final notice = key.currentContext;
    if (notice != null && notice.mounted) {
      Scrollable.ensureVisible(notice, alignment: 0.5, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  });
}

/// The places left and the most per reservation, under the counters.
List<Widget> _placesHint(BuildContext context, Ramble ramble, ReservationDraft draft) {
  final left = ramble.placesLeft;
  final most = '${peopleCount(draft.maxParticipants)} au plus par réservation.';
  return [
    const SizedBox(height: 6),
    Text(
      left == null ? most : (left <= 0 ? 'Complet : votre réservation passera en liste d\'attente. $most' : '${ramble.placesText}. $most'),
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];
}

/// The balade in brief, at the top of the form on a phone.
class _RambleStrip extends StatelessWidget {
  const _RambleStrip({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          height: 72,
          child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(12)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ramble.title, style: text.titleMedium?.copyWith(fontSize: 17), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              if (date != null)
                Text(ramble.durationText == null ? dateAndHour(date) : '${dateAndHour(date)}, pendant ${ramble.durationText}', style: text.bodySmall),
              if (ramble.location?.isNotEmpty == true) Text(ramble.location!, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// The recap on the right on desktop: the balade, the places chosen per tariff, the estimated total and the call.
class _Recap extends StatelessWidget {
  const _Recap({required this.ramble, required this.draft, required this.button, this.caption});

  final Ramble ramble;
  final ReservationDraft draft;
  final Widget button;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    return TunnelPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: RambleCover(
              ramble: ramble,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (date != null) ...[
                  Text(capitalized(dateAndHour(date)), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Charte.shadowGreen)),
                  const SizedBox(height: 6),
                ],
                Text(ramble.title, style: text.headlineSmall),
                const SizedBox(height: 10),
                GuidesLine(guides: ramble.guides, size: 26),
                if (ramble.location?.isNotEmpty == true) ...[const SizedBox(height: 8), Text(ramble.location!, style: text.bodySmall)],
                const Filet(),
                ..._tariffLines(draft),
                const SizedBox(height: 6),
                AmountLine(label: 'Total estimé', amount: formatCents(draft.estimatedAmountCents), strong: true),
                const SizedBox(height: 4),
                Text(caption ?? _nothingToPayToday(ramble), style: text.bodySmall),
                const SizedBox(height: 16),
                button,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _tariffLines(ReservationDraft draft) {
  final counts = <String, int>{};
  for (final participant in draft.participants) {
    counts[participant.priceLabel] = (counts[participant.priceLabel] ?? 0) + 1;
  }
  return [
    for (final MapEntry(key: label, value: count) in counts.entries)
      AmountLine(
        label: '$count × ${draft.hasTariffChoice ? label : (count > 1 ? 'personnes' : 'personne')}',
        amount: formatCents(count * ((draft.prices.where((p) => p.label == label).firstOrNull?.amount ?? 0) * 100).round()),
      ),
  ];
}

String _nothingToPayToday(Ramble ramble) => nothingToPayToday(pays: ramble.paymentEnabled, rambleDate: ramble.date, full: ramble.isFull);

/// The bar fixed at the bottom of a phone: the amount, what it means, and the call.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.amount, required this.caption, required this.button});

  final String amount;
  final String caption;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        color: Charte.surface,
        border: Border(top: BorderSide(color: Charte.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(amount, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                    Text(caption, style: text.bodySmall?.copyWith(fontSize: 12.5)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(child: button),
            ],
          ),
        ),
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
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Il manque un prénom ou un nom.')));
      return;
    }
    final count = ref.read(_addition).draft.total;
    final added = await ref.read(_addition.notifier).submit();
    if (!mounted) return;
    if (added == null) {
      if (ref.read(_addition).error != null) _showError(_errorKey);
      return;
    }

    final done = count > 1 ? 'Participants ajoutés' : 'Participant ajouté';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(added.paymentUnavailable ? '$done. $kPaymentUnavailableMessage' : done)));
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

    final main = <Widget>[
      if (!wide) ...[_RambleStrip(ramble: widget.ramble), const SizedBox(height: 28)],
      TunnelNotice('Votre réservation compte déjà ${participantsCount(count)}. Ajoutez ici ceux qui viennent en plus.'),
      const SizedBox(height: 24),
      if (addition.full)
        TunnelNotice(
          addition.room <= 0
              ? 'Votre réservation compte déjà le nombre maximum de participants pour cette balade.'
              : 'Il ne reste plus de place sur cette balade : aucun participant ne peut être ajouté.',
          kind: NoticeKind.error,
        )
      else ...[
        const BlockTitle('Combien êtes-vous en plus\u00a0?'),
        DraftCounters(draft: draft, onIncrement: notifier.increment, onDecrement: notifier.decrement),
        const SizedBox(height: 32),
        const BlockTitle('Les participants'),
        ParticipantsFields(
          draft: draft,
          canBeBooker: canBeBooker,
          firstNumber: count + 1,
          onChanged: (i, {firstName, lastName, isBooker}) => notifier.updateParticipant(i, firstName: firstName, lastName: lastName, isBooker: isBooker),
        ),
        if (addition.doesNotFit) ...[
          const SizedBox(height: 12),
          TunnelNotice(
            'Il ne reste que ${peopleCount(placesLeft!).replaceAll('personne', 'place')} sur cette balade : l\'ajout doit tenir entièrement dans les places restantes.',
            kind: NoticeKind.error,
          ),
        ],
        const SizedBox(height: 12),
        if (_reservation.status == 'waiting_list')
          const TunnelNotice('Votre réservation est en liste d\'attente : les participants ajoutés y restent avec elle.', kind: NoticeKind.warning)
        else if (_reservation.status == 'confirmed')
          TunnelNotice(
            widget.ramble.paymentEnabled
                ? 'Votre réservation est confirmée : les participants ajoutés le sont aussi, et leurs tarifs sont à payer tout de suite.'
                : 'Votre réservation est confirmée : les participants ajoutés le sont aussi.',
          ),
      ],
      if (addition.error != null) ...[const SizedBox(height: 16), TunnelNotice(addition.error!, key: _errorKey, kind: NoticeKind.error)],
    ];

    return Form(
      key: _formKey,
      child: TunnelPage(
        title: 'Qui s\'ajoute\u00a0?',
        bottomBar: wide || addition.full
            ? null
            : _BottomBar(
                amount: formatCents(draft.estimatedAmountCents),
                caption: paysNow ? 'à payer tout de suite' : 'estimé, rien à payer aujourd\'hui',
                button: CallToActionButton(label: label, onPressed: onPressed),
              ),
        children: [
          BackLink(label: 'Ma réservation', onTap: () => context.go('/mes-reservations/${_reservation.id}')),
          const TunnelTitle(title: 'Qui s\'ajoute\u00a0?'),
          SizedBox(height: wide ? 32 : 20),
          if (wide)
            TwoColumns(
              main: main,
              aside: _Recap(
                ramble: widget.ramble,
                draft: draft,
                caption: paysNow ? 'À payer tout de suite, par carte ou bon cadeau.' : nothingToPayForAddition(pays: widget.ramble.paymentEnabled),
                button: CallToActionButton(label: label, expand: true, onPressed: addition.full ? null : onPressed),
              ),
            )
          else
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: main),
        ],
      ),
    );
  }
}
