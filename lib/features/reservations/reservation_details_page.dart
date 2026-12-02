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

    return TunnelPage(
      children: [
        BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
        if (!wide && cover != null) ...[cover, const SizedBox(height: 18)],
        const Overline('Ma réservation'),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => context.go('/balades/${reservation.rambleId}'),
          child: Text(
            reservation.ramble?.title ?? ramble?.title ?? 'Balade',
            style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 27, color: Charte.ink),
          ),
        ),
        if (ramble != null && ramble.guides.isNotEmpty) ...[const SizedBox(height: 10), GuidesLine(guides: ramble.guides, fullNames: true)],
        SizedBox(height: wide ? 32 : 22),
        TwoColumns(
          main: [
            _WhereItStands(progress: progress),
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
            if (!progress.isCancelled) ...[
              const SizedBox(height: 36),
              ActionLink('Annuler la réservation', color: Charte.darkRed, onTap: () => cancelReservation(context, ref, reservation)),
            ],
          ],
          aside: Column(
            children: [
              if (wide && cover != null) ...[cover, const SizedBox(height: 16)],
              aside,
            ],
          ),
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
    final status = progress.reservation.status;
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
          if (status == 'pending' || (status == 'confirmed' && !progress.isPast)) ...[
            const Filet(),
            StepsTimeline(steps: progress.steps, current: progress.currentStep),
          ],
        ],
      ),
    );
  }
}

class _ParticipantRow extends ConsumerWidget {
  const _ParticipantRow({required this.reservation, required this.participant});

  final Reservation reservation;
  final Participant participant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              spacing: 16,
              children: [
                if (canEdit || specify)
                  ActionLink(
                    specify ? 'Préciser le tarif' : 'Modifier',
                    color: Charte.muted,
                    onTap: () => editParticipant(context, ref, reservation, participant),
                  ),
                ActionLink('Retirer', color: Charte.muted, onTap: () => removeParticipant(context, ref, reservation, participant)),
              ],
            ),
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
    final vouchers = reservation.giftVoucherUses.fold(0, (sum, use) => sum + use.netAmount);
    final card = reservation.amountPaidByCard > 0 ? reservation.amountPaidByCard : reservation.amountPaid - vouchers;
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
