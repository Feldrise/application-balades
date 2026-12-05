import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/core/phone_utils.dart';
import 'package:balade/features/admin/ramble_details_page/widgets/ramble_sheet_actions.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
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
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// « Ma réservation » `/mes-reservations/:id`, the target of the emails: where it stands and what to do now, who comes,
/// the payment, then the meeting point, the guide and what to bring apart, on the right on desktop.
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
      loading: () => const TunnelPage(
        children: [SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))],
      ),
      error: (_, _) => TunnelPage(
        children: [
          BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
          const TunnelNotice('Impossible de charger cette réservation.', kind: NoticeKind.error),
          const SizedBox(height: 12),
          TextButton.icon(onPressed: () => ref.invalidate(reservationProvider(reservationId)), icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
        ],
      ),
      data: (reservation) => _Detail(reservation: reservation),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final rambleAsync = ref.watch(reservationRambleProvider(reservation.rambleId));
    final ramble = rambleAsync.valueOrNull;
    final progress = BookingProgress(reservation, ramble: ramble, now: ref.watch(reservationClockProvider)());
    final active = !progress.isCancelled && !progress.isPast;

    final cover = ramble == null
        ? null
        : AspectRatio(
            aspectRatio: 16 / 10,
            child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(20)),
          );
    final aside = ramble != null
        ? MeetingPanel(ramble: ramble, date: progress.rambleDate)
        : rambleAsync.hasError
        ? TunnelPanel(
            color: Charte.paleGreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Le rendez-vous, le guide et l\'équipement n\'ont pas pu être chargés.', style: text.bodyMedium),
                TextButton.icon(
                  onPressed: () => ref.invalidate(reservationRambleProvider(reservation.rambleId)),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();

    final status = <Widget>[
      _WhereItStands(progress: progress),
      if (refundToAskTheGuide(reservation)) ...[const SizedBox(height: 16), _RefundNotice(reservation: reservation, ramble: ramble)],
    ];
    final details = <Widget>[
      const SizedBox(height: 36),
      BlockTitle(
        'Qui vient',
        trailing: active && canAddParticipants(reservation)
            ? ActionLink('+ Ajouter des participants', onTap: () => context.go('/balades/${reservation.rambleId}/reserver'))
            : null,
      ),
      for (final (i, participant) in reservation.participants.indexed) ...[
        if (i > 0) const Divider(height: 1, color: Charte.line),
        _ParticipantRow(reservation: reservation, participant: participant),
      ],
      if (reservation.estimatedAmount > 0 || reservation.hasMissingPrices || reservation.amountPaid > 0) ...[
        const SizedBox(height: 32),
        _Payment(reservation: reservation),
      ],
    ];
    final cancel = <Widget>[
      if (!progress.isCancelled) ...[
        const SizedBox(height: 36),
        ActionLink('Annuler la réservation', color: Charte.darkRed, onTap: () => cancelReservation(context, ref, reservation)),
      ],
    ];

    return TunnelPage(
      title: 'Ma réservation · ${reservation.ramble?.title ?? ramble?.title ?? 'Balade'}',
      children: [
        BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
        if (!wide && cover != null) ...[cover, const SizedBox(height: 18)],
        const Overline('Ma réservation'),
        const SizedBox(height: 8),
        FocusRing(
          borderRadius: BorderRadius.circular(4),
          child: InkWell(
            onTap: () => context.go('/balades/${reservation.rambleId}'),
            child: Text(
              reservation.ramble?.title ?? ramble?.title ?? 'Balade',
              style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 27, color: Charte.ink),
            ),
          ),
        ),
        if (ramble != null && ramble.guides.isNotEmpty) ...[const SizedBox(height: 10), GuidesLine(guides: ramble.guides, fullNames: true)],
        SizedBox(height: wide ? 32 : 22),
        if (wide)
          TwoColumns(
            main: [...status, ...details, ...cancel],
            aside: Column(
              children: [
                if (cover != null) ...[cover, const SizedBox(height: 16)],
                aside,
              ],
            ),
          )
        else
          // On a phone, the meeting comes right after the status, and cancelling at the very bottom.
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [...status, const SizedBox(height: 28), aside, ...details, ...cancel],
          ),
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
    return TunnelPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookingStatusPill(status: progress.status, size: 13.5),
          const SizedBox(height: 12),
          Text(progress.nextStep, style: Theme.of(context).textTheme.bodyLarge),
          if (progress.actionNeeded) ...[
            const SizedBox(height: 16),
            progress.canConfirmNow
                ? CallToActionButton(
                    label: progress.pays ? 'Confirmer et payer ${formatMoney(progress.amountDue)}' : 'Confirmer qui vient',
                    onPressed: () => context.go(confirmLocation(id)),
                  )
                : CallToActionButton(label: 'Payer ${formatMoney(progress.amountDue)}', onPressed: () => context.go(reservationPaymentLocation(id))),
          ],
          if (progress.showsSteps) ...[
            const Filet(),
            StepsTimeline(steps: progress.steps, current: progress.currentStep),
          ],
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
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${participant.firstName} ${participant.lastName}${participant.isBooker ? ' (vous)' : ''}', style: text.bodyLarge),
          if (tariff.isNotEmpty)
            Text(
              tariff,
              style: participant.priceMissing ? text.bodySmall?.copyWith(color: Charte.ink, fontWeight: FontWeight.w700) : text.bodySmall,
            ),
          if (reservation.status != 'cancelled')
            Wrap(
              spacing: 24,
              children: [
                if (canEdit || specify) ActionLink(specify ? 'Préciser le tarif' : 'Modifier', color: Charte.muted, onTap: () => setState(() => _editing = true)),
                ActionLink('Retirer', color: Charte.muted, onTap: () => removeParticipant(context, ref, reservation, participant)),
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
    if (!_formKey.currentState!.validate()) return;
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
            TextFormField(
              controller: _firstName,
              enabled: !paid,
              decoration: const InputDecoration(labelText: 'Prénom *'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'Prénom requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              enabled: !paid,
              decoration: const InputDecoration(labelText: 'Nom *'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value?.trim().isEmpty ?? true) ? 'Nom requis' : null,
            ),
            if (rambleAsync.isLoading) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
            if (prices.length > 1) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: prices.any((p) => p.label == _priceLabel) ? _priceLabel : null,
                decoration: const InputDecoration(labelText: 'Tarif *'),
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
                FilledButton(onPressed: rambleAsync.isLoading || _isSaving ? null : () => _save(prices), child: const Text('Enregistrer')),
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
    return TunnelPanel(
      color: Charte.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reservation.status == 'cancelled'
                ? 'Vous aviez déjà payé cette réservation. Aucun remboursement n\'est automatique : contactez $whom pour en discuter.'
                : 'Vous avez payé ${formatMoney(reservation.amountPaid - reservation.estimatedAmount)} de plus que ce que coûte maintenant votre réservation. '
                      'Aucun remboursement n\'est automatique : contactez $whom pour en discuter.',
            style: text.bodyMedium,
          ),
          for (final guide in guides) ...[
            const SizedBox(height: 10),
            Text('${guide.firstName} ${guide.lastName}', style: text.titleSmall),
            SelectableText([?formatStoredPhone(guide.phone), if (guide.email.isNotEmpty) guide.email].join(' · '), style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// « Paiement »: the total, the gift vouchers, what the card paid, and what is left to pay.
class _Payment extends StatelessWidget {
  const _Payment({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final card = paidByCard(reservation);
    final due = reservation.amountDue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BlockTitle('Paiement'),
        AmountLine(label: 'Total', amount: formatReservationAmount(reservation)),
        for (final use in reservation.giftVoucherUses)
          AmountLine(label: giftVoucherUseLabel(use), amount: formatMoney(use.netAmount), color: Charte.shadowGreen),
        if (card > 0) AmountLine(label: 'Payé par carte', amount: formatMoney(card)),
        if (reservation.status == 'confirmed' && due > 0)
          AmountLine(label: 'Reste à payer', amount: formatMoney(due), strong: true)
        else if (reservation.amountPaid > 0 && due <= 0)
          AmountLine(label: 'Tout est payé', amount: formatMoney(reservation.amountPaid), strong: true, color: Charte.shadowGreen),
      ],
    );
  }
}

/// The pale green panel of the day: the meeting point with Maps, the guides to call or write to, what to bring.
class MeetingPanel extends StatelessWidget {
  const MeetingPanel({super.key, required this.ramble, required this.date});

  final Ramble ramble;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final point = meetingPointOf(ramble);
    final equipment = ramble.equipmentNeeded?.trim() ?? '';
    final prerequisites = ramble.prerequisites?.trim() ?? '';
    return TunnelPanel(
      color: Charte.paleGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Overline('Rendez-vous'),
          const SizedBox(height: 6),
          if (date != null) Text(dateAndHour(date!), style: text.titleLarge),
          const SizedBox(height: 4),
          Text(point ?? 'Lieu communiqué par le guide', style: text.bodyMedium),
          if (point != null || (ramble.meetingLatitude != null && ramble.meetingLongitude != null))
            ActionLink('Ouvrir dans Maps', onTap: () => openMeetingPoint(context, ramble)),
          if (ramble.guides.isNotEmpty) ...[
            const Filet(),
            Overline(ramble.guides.length > 1 ? 'Vos guides' : 'Votre guide'),
            const SizedBox(height: 10),
            for (final guide in ramble.guides) _GuideContact(guide: guide),
          ],
          if (equipment.isNotEmpty || prerequisites.isNotEmpty) ...[
            const Filet(),
            const Overline('À prévoir'),
            const SizedBox(height: 6),
            if (equipment.isNotEmpty) Text(equipment, style: text.bodyMedium),
            if (equipment.isNotEmpty && prerequisites.isNotEmpty) const SizedBox(height: 8),
            if (prerequisites.isNotEmpty) Text(prerequisites, style: text.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class _GuideContact extends StatelessWidget {
  const _GuideContact({required this.guide});

  final Guide guide;

  Future<void> _open(BuildContext context, Uri uri, String failure) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failure)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tel = phoneToTelUri(guide.phone);
    final phone = tel == null ? null : formatStoredPhone(guide.phone) ?? tel;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GuidePortrait(guide: guide, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${guide.firstName} ${guide.lastName}', style: text.titleMedium),
                Text([?phone, if (guide.email.isNotEmpty) guide.email].join(' · '), style: text.bodySmall),
                Wrap(
                  spacing: 14,
                  children: [
                    if (tel != null)
                      ActionLink(
                        'Appeler',
                        onTap: () => _open(context, Uri(scheme: 'tel', path: tel), 'Impossible de lancer l\'appel'),
                      ),
                    if (guide.email.isNotEmpty)
                      ActionLink(
                        'Écrire',
                        onTap: () => _open(context, Uri(scheme: 'mailto', path: guide.email), 'Impossible d\'ouvrir le client mail'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
