import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/core/phone_utils.dart';
import 'package:balade/features/admin/ramble_details_page/widgets/ramble_sheet_actions.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/user_reservations_page.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// « Ma réservation » `/mes-reservations/:id`, the target of the emails: where it stands and what to do now, who comes,
/// then apart, on the right on desktop, its ticket (when, where, what is paid), the guide and what to bring.
class ReservationDetailsPage extends ConsumerWidget {
  const ReservationDetailsPage({super.key, required this.reservationId});

  final int reservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authenticationProvider) == null) {
      return SignInInvite(title: 'Ma réservation', message: 'Connectez-vous pour voir votre réservation', redirection: '/mes-reservations/$reservationId');
    }

    final reservation = ref.watch(reservationProvider(reservationId));
    return reservation.when(
      loading: () => const TunnelPage(children: [PublicLoading()]),
      error: (_, _) => ReservationFailed(onRetry: () => ref.invalidate(reservationProvider(reservationId))),
      data: (reservation) => _Detail(reservation: reservation),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final rambleAsync = ref.watch(reservationRambleProvider(reservation.rambleId));
    final ramble = rambleAsync.valueOrNull;
    final progress = BookingProgress(reservation, ramble: ramble, now: ref.watch(reservationClockProvider)());
    final active = !progress.isCancelled && !progress.isPast;
    final title = reservation.ramble?.title ?? ramble?.title ?? 'Balade';
    const gap = SizedBox(height: Valeurs.espace24);

    final aside = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WhenAndHowMuch(reservation: reservation, ramble: ramble, date: progress.rambleDate, booked: !progress.isCancelled),
        if (ramble != null && MeetingPanel.hasAny(ramble)) ...[gap, MeetingPanel(ramble: ramble)],
        if (rambleAsync.hasError) ...[
          gap,
          Message(
            'Le rendez-vous, le guide et l\'équipement n\'ont pas pu être chargés.',
            kind: MessageKind.error,
            action: OutlinedButton(onPressed: () => ref.invalidate(reservationRambleProvider(reservation.rambleId)), child: const Text('Réessayer')),
          ),
        ],
      ],
    );
    final status = <Widget>[
      _WhereItStands(progress: progress),
      if (refundToAskTheGuide(reservation)) ...[gap, _RefundNotice(reservation: reservation, ramble: ramble)],
    ];
    final details = <Widget>[
      PublicBlock(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: 'Qui vient',
              trailing: active && canAddParticipants(reservation)
                  ? UnderlinedLink(label: 'Ajouter des participants', onTap: () => context.go('/balades/${reservation.rambleId}/reserver'))
                  : null,
            ),
            for (final (i, participant) in reservation.participants.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _ParticipantRow(reservation: reservation, participant: participant),
            ],
          ],
        ),
      ),
      if (!progress.isCancelled) ...[
        const SizedBox(height: Valeurs.espace16),
        Align(
          alignment: Alignment.centerLeft,
          child: UnderlinedLink(
            label: 'Annuler la réservation',
            color: Valeurs.couleurErreur,
            onTap: () => cancelReservation(context, ref, reservation),
            acts: true,
          ),
        ),
      ],
    ];

    return TunnelPage(
      title: 'Ma réservation · $title',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FocusRing(
            child: InkWell(
              onTap: () => context.go('/balades/${reservation.rambleId}'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Semantics(
                    header: true,
                    headingLevel: 1,
                    child: CleanBreaks(child: Text(title, style: text.displayLarge)),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (ramble != null && ramble.guides.isNotEmpty) ...[const SizedBox(height: Valeurs.espace12), GuidesLine(guides: ramble.guides)],
        gap,
        if (PublicLayout.isWide(context))
          PublicColumns(
            content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...status, gap, ...details]),
            aside: aside,
          )
        else
          // On a phone, the meeting comes right after the status, and cancelling at the very bottom.
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...status, gap, aside, gap, ...details]),
      ],
    );
  }
}

/// « Où en est-on »: the status, the next step in one sentence, the call when there is something to do, the steps.
class _WhereItStands extends StatelessWidget {
  const _WhereItStands({required this.progress});

  final BookingProgress progress;

  @override
  Widget build(BuildContext context) {
    final id = progress.reservation.id;
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingStatusText(status: progress.status),
          const SizedBox(height: Valeurs.espace12),
          Text(progress.nextStep, style: Theme.of(context).textTheme.bodyLarge),
          if (progress.actionNeeded) ...[
            const SizedBox(height: Valeurs.espace16),
            progress.canConfirmNow
                ? CallToActionButton(
                    label: progress.pays ? 'Confirmer et payer ${formatMoney(progress.amountDue)}' : 'Confirmer qui vient',
                    onPressed: () => context.go(confirmLocation(id)),
                  )
                : CallToActionButton(label: 'Payer ${formatMoney(progress.amountDue)}', onPressed: () => context.go(reservationPaymentLocation(id))),
          ],
          if (progress.showsSteps) ...[const SizedBox(height: Valeurs.espace32), StepsTimeline(steps: progress.steps, current: progress.currentStep)],
        ],
      ),
    );
  }
}

/// The ticket of the reservation, as on its confirmation: when and where, then what is paid and what is left to pay. A
/// cancelled reservation has no ticket any more, the same words in a white block.
class _WhenAndHowMuch extends StatelessWidget {
  const _WhenAndHowMuch({required this.reservation, required this.ramble, required this.date, required this.booked});

  final Reservation reservation;
  final Ramble? ramble;
  final DateTime? date;
  final bool booked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ramble = this.ramble;
    final point = meetingPointOf(ramble);
    final card = paidByCard(reservation);
    final due = reservation.amountDue;
    final where = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (date != null) TicketDate(dateAndHour(date!)),
        Text('Rendez-vous', style: text.titleMedium),
        Text(point ?? reservation.ramble?.location ?? 'Lieu communiqué par le guide', style: text.bodyLarge),
        if (ramble != null && (point != null || (ramble.meetingLatitude != null && ramble.meetingLongitude != null)))
          UnderlinedLink(label: 'Ouvrir dans Maps', onTap: () => openMeetingPoint(context, ramble)),
      ],
    );
    final amounts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountLine(label: 'Total', amount: formatReservationAmount(reservation)),
        for (final use in reservation.giftVoucherUses) AmountLine(label: giftVoucherUseLabel(use), amount: formatMoney(use.netAmount)),
        if (card > 0) AmountLine(label: 'Payé par carte', amount: formatMoney(card)),
        if (reservation.status == 'confirmed' && due > 0)
          AmountLine(label: 'Reste à payer', amount: formatMoney(due), strong: true)
        else if (reservation.amountPaid > 0 && due <= 0)
          AmountLine(label: 'Tout est payé', amount: formatMoney(reservation.amountPaid), strong: true),
        const SizedBox(height: Valeurs.espace8),
        Text('Réservation n°\u00a0${reservation.id}', style: text.labelSmall),
      ],
    );
    if (booked) return Ticket(top: where, stub: amounts);
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          where,
          const SizedBox(height: Valeurs.espace16),
          amounts,
        ],
      ),
    );
  }
}

/// A participant: their name and tariff, with « Modifier » (in place) and « Retirer » while the reservation is not
/// cancelled.
class _ParticipantRow extends ConsumerStatefulWidget {
  const _ParticipantRow({required this.reservation, required this.participant});

  final Reservation reservation;
  final Participant participant;

  @override
  ConsumerState<_ParticipantRow> createState() => _ParticipantRowState();
}

class _ParticipantRowState extends ConsumerState<_ParticipantRow> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final reservation = widget.reservation;
    final participant = widget.participant;
    if (_editing) {
      return _ParticipantEditor(reservation: reservation, participant: participant, onClosed: () => setState(() => _editing = false));
    }

    final text = Theme.of(context).textTheme;
    final tariff = participant.priceMissing ? 'Tarif à préciser' : formatParticipantTariff(participant);
    final canEdit = canModifyParticipants(reservation);
    final specify = canSpecifyMissingPrice(reservation, participant);
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${participant.firstName} ${participant.lastName}${participant.isBooker ? ' (vous)' : ''}', style: text.titleMedium),
          if (tariff.isNotEmpty) participant.priceMissing ? StatusText(tariff, tone: StatusTone.soon) : Text(tariff, style: text.bodyLarge),
          if (reservation.status != 'cancelled')
            Wrap(
              spacing: Valeurs.espace24,
              children: [
                if (canEdit || specify)
                  UnderlinedLink(label: specify ? 'Préciser le tarif' : 'Modifier', onTap: () => setState(() => _editing = true), acts: true),
                UnderlinedLink(label: 'Retirer', onTap: () => removeParticipant(context, ref, reservation, participant), acts: true),
              ],
            ),
        ],
      ),
    );
  }
}

/// The name and tariff of a participant changed in place, before payment; once paid, only a missing tariff is
/// specified.
class _ParticipantEditor extends ConsumerStatefulWidget {
  const _ParticipantEditor({required this.reservation, required this.participant, required this.onClosed});

  final Reservation reservation;
  final Participant participant;
  final VoidCallback onClosed;

  @override
  ConsumerState<_ParticipantEditor> createState() => _ParticipantEditorState();
}

class _ParticipantEditorState extends ConsumerState<_ParticipantEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.participant.firstName);
  late final _lastName = TextEditingController(text: widget.participant.lastName);
  late String? _priceLabel = widget.participant.priceMissing ? null : widget.participant.priceLabel;
  bool _isSaving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  Future<void> _save(List<RamblePrice> prices) async {
    if (!validateOrFocus(_formKey)) return;
    final priceLabel = prices.length > 1 ? _priceLabel! : (prices.isEmpty ? widget.participant.priceLabel : prices.first.label);
    setState(() => _isSaving = true);
    final saved = await saveParticipant(
      context,
      ref,
      widget.reservation,
      widget.participant,
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      priceLabel: priceLabel,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) widget.onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final paid = widget.reservation.hasSuccessfulPayment;
    final rambleAsync = ref.watch(reservationRambleProvider(widget.reservation.rambleId));
    final prices = rambleAsync.valueOrNull?.prices ?? const <RamblePrice>[];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelledField(
              label: 'Prénom',
              controller: _firstName,
              enabled: !paid,
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'Prénom requis' : null,
            ),
            const SizedBox(height: Valeurs.espace12),
            LabelledField(
              label: 'Nom',
              controller: _lastName,
              enabled: !paid,
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'Nom requis' : null,
            ),
            if (rambleAsync.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: Valeurs.espace12),
                child: PublicLoading(height: 0),
              ),
            if (prices.length > 1) ...[
              const SizedBox(height: Valeurs.espace12),
              ExcludeSemantics(child: Text('Tarif', style: Theme.of(context).textTheme.titleMedium)),
              const SizedBox(height: Valeurs.espace4),
              DropdownButtonFormField<String>(
                initialValue: prices.any((p) => p.label == _priceLabel) ? _priceLabel : null,
                hint: const Text('Choisissez un tarif'),
                icon: const Icon(LucideIcons.chevronDown),
                items: [for (final price in prices) DropdownMenuItem(value: price.label, child: Text(price.label))],
                onChanged: (value) => setState(() => _priceLabel = value),
                validator: (value) => value == null ? 'Tarif requis' : null,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(onPressed: rambleAsync.isLoading || _isSaving ? null : () => _save(prices), child: const Text('Enregistrer')),
                TextButton(onPressed: _isSaving ? null : widget.onClosed, child: const Text('Annuler')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// No refund is automatic: the booker who paid more than the reservation now costs contacts the guide.
class _RefundNotice extends StatelessWidget {
  const _RefundNotice({required this.reservation, required this.ramble});

  final Reservation reservation;
  final Ramble? ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final guides = ramble?.guides ?? const <Guide>[];
    final whom = guides.length > 1 ? 'vos guides' : 'votre guide';
    return Message(
      reservation.status == 'cancelled'
          ? 'Vous aviez déjà payé cette réservation. Aucun remboursement n\'est automatique : contactez $whom pour en discuter.'
          : 'Vous avez payé ${formatMoney(reservation.amountPaid - reservation.estimatedAmount)} de plus que ce que coûte maintenant votre réservation. '
                'Aucun remboursement n\'est automatique : contactez $whom pour en discuter.',
      kind: MessageKind.warning,
      action: guides.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final guide in guides) ...[
                  Text('${guide.firstName} ${guide.lastName}', style: text.titleMedium),
                  SelectableText([?formatStoredPhone(guide.phone), if (guide.email.isNotEmpty) guide.email].join(', '), style: text.bodyLarge),
                ],
              ],
            ),
    );
  }
}

/// What helps on the day: the guides to call or write to, what to bring.
class MeetingPanel extends StatelessWidget {
  const MeetingPanel({super.key, required this.ramble});

  final Ramble ramble;

  /// Whether there is something to tell about [ramble].
  static bool hasAny(Ramble ramble) => ramble.guides.isNotEmpty || _toBring(ramble).isNotEmpty;

  static List<String> _toBring(Ramble ramble) => [?ramble.equipmentNeeded?.trim(), ?ramble.prerequisites?.trim()].where((line) => line.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final toBring = _toBring(ramble);
    return PublicBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ramble.guides.isNotEmpty) ...[
            SectionHeading(title: ramble.guides.length > 1 ? 'Vos guides' : 'Votre guide'),
            const SizedBox(height: Valeurs.espace12),
            for (final guide in ramble.guides) _GuideContact(guide: guide),
          ],
          if (toBring.isNotEmpty) ...[
            if (ramble.guides.isNotEmpty) const SizedBox(height: Valeurs.espace16),
            const SectionHeading(title: 'À prévoir'),
            for (final line in toBring) ...[const SizedBox(height: Valeurs.espace8), Text(line, style: text.bodyLarge)],
          ],
        ],
      ),
    );
  }
}

class _GuideContact extends StatelessWidget {
  const _GuideContact({required this.guide});

  final Guide guide;

  /// Nothing more to tell when no application opens: the number and the address are written just above.
  Future<void> _open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tel = phoneToTelUri(guide.phone);
    final phone = tel == null ? null : formatStoredPhone(guide.phone) ?? tel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GuidePortrait(guide: guide),
        const SizedBox(width: Valeurs.espace12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(guide.fullName, style: text.titleMedium),
              for (final line in [?phone, if (guide.email.isNotEmpty) guide.email]) CleanBreaks(child: Text(line, style: text.bodyLarge)),
              Wrap(
                spacing: Valeurs.espace24,
                children: [
                  if (tel != null)
                    UnderlinedLink(
                      label: 'Appeler',
                      onTap: () => _open(Uri(scheme: 'tel', path: tel)),
                    ),
                  if (guide.email.isNotEmpty)
                    UnderlinedLink(
                      label: 'Écrire',
                      onTap: () => _open(Uri(scheme: 'mailto', path: guide.email)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
