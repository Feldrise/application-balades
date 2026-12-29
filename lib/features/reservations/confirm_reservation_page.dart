import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/confirm_reservation_provider.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// « Qui vient le 4 décembre ? » `/mes-reservations/:id/confirmer`, the link of the email asking to confirm: the
/// booker unticks who no longer comes, sees the total again, and confirms the others, then pays. A reservation that
/// is not, or no longer, to confirm leads back to its detail.
class ConfirmReservationPage extends ConsumerWidget {
  const ConfirmReservationPage({super.key, required this.reservationId});

  final int reservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authenticationProvider) == null) {
      return SignInInvite(
        title: 'Confirmer ma réservation',
        message: 'Connectez-vous pour confirmer votre réservation',
        redirection: '/mes-reservations/$reservationId/confirmer',
      );
    }
    final reservation = ref.watch(reservationProvider(reservationId));
    return reservation.when(
      loading: () => const TunnelPage(children: [PublicLoading()]),
      error: (_, _) => const ReservationFailed(),
      data: (reservation) => _ConfirmForm(reservation: reservation),
    );
  }
}

class _ConfirmForm extends ConsumerStatefulWidget {
  const _ConfirmForm({required this.reservation});

  final Reservation reservation;

  @override
  ConsumerState<_ConfirmForm> createState() => _ConfirmFormState();
}

class _ConfirmFormState extends ConsumerState<_ConfirmForm> {
  Reservation get _reservation => widget.reservation;

  AutoDisposeStateNotifierProvider<ConfirmReservationNotifier, Confirmation> get _confirmation => confirmReservationProvider(_reservation.id);

  @override
  void initState() {
    super.initState();
    _leaveWhenNotToConfirm();
  }

  @override
  void didUpdateWidget(_ConfirmForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final notifier = ref.read(_confirmation.notifier);
    // Providers cannot change while the page builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) notifier.keepParticipantsOf(_reservation);
    });
    _leaveWhenNotToConfirm();
  }

  bool get _done => ref.read(_confirmation).confirmed != null;

  void _leaveWhenNotToConfirm() {
    if (_done || canConfirm(_reservation, now: ref.read(reservationClockProvider)())) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_done) context.go('/mes-reservations/${_reservation.id}');
    });
  }

  Future<void> _confirm() async {
    if (!await ref.read(_confirmation.notifier).confirm() || !mounted) return;
    final confirmed = ref.read(_confirmation).confirmed!;
    if (confirmed.payment != null) {
      context.go(reservationPaymentLocation(_reservation.id), extra: confirmed.payment);
    } else {
      showBriefMessage(
        ScaffoldMessenger.of(context),
        confirmed.paymentUnavailable ? 'Réservation confirmée. $kPaymentUnavailableMessage' : 'Réservation confirmée',
      );
      context.go('/mes-reservations/${_reservation.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final confirmation = ref.watch(_confirmation);
    final notifier = ref.read(_confirmation.notifier);
    final coming = notifier.coming(_reservation);
    final total = coming.fold(0, (sum, p) => sum + (p.priceAmount * 100).round());
    final ramble = ref.watch(reservationRambleProvider(_reservation.rambleId)).valueOrNull;
    final pays = (ramble?.paymentEnabled ?? false) && total > 0;
    final date = (_reservation.ramble?.date ?? ramble?.date)?.toLocal();
    final deadline = confirmationDeadline(_reservation)?.toLocal();
    final missingPrices = coming.any((p) => p.priceMissing);
    final title = date == null ? 'Qui vient\u00a0?' : 'Qui vient le ${_dayOfMonth(date)}\u00a0?';
    const gap = SizedBox(height: Valeurs.espace24);

    return TunnelPage(
      title: title,
      children: [
        BackLink(label: 'Ma réservation', onTap: () => context.go('/mes-reservations/${_reservation.id}')),
        PageHeading(title: title, lead: 'Décochez ceux qui ne viennent plus${pays ? ' : vous ne payez que pour les présents' : ''}.'),
        gap,
        PublicColumns(
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PublicBlock(
                child: Column(
                  children: [
                    for (final participant in _reservation.participants)
                      _ParticipantCheck(
                        participant: participant,
                        comes: !confirmation.away.contains(participant.id),
                        onTap: () => notifier.toggle(_reservation, participant),
                      ),
                  ],
                ),
              ),
              if (missingPrices) ...[
                gap,
                Message(
                  'Le tarif de certains participants est inconnu : précisez-le depuis votre réservation avant de confirmer.',
                  kind: MessageKind.warning,
                  action: UnderlinedLink(label: 'Préciser les tarifs', onTap: () => context.go('/mes-reservations/${_reservation.id}')),
                ),
              ],
              if (confirmation.error != null) ...[gap, Message(confirmation.error!, kind: MessageKind.error)],
              if (deadline != null) ...[
                gap,
                Message(
                  'Sans confirmation avant le ${dayAndMonth(deadline)} à ${hourOf(deadline)}, la réservation est annulée et ses places libérées.',
                  kind: MessageKind.warning,
                ),
              ],
            ],
          ),
          aside: Ticket(
            top: TicketRamble(
              title: _reservation.ramble?.title ?? ramble?.title ?? 'Votre balade',
              date: date,
              place: meetingPointOf(ramble) ?? _reservation.ramble?.location,
              ramble: ramble,
            ),
            stub: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AmountLine(label: pays ? 'À payer' : 'Total', amount: formatMoney(total), strong: true),
                const SizedBox(height: Valeurs.espace16),
                CallToActionButton(
                  label: confirmation.isSubmitting
                      ? 'Confirmation en cours…'
                      : pays
                      ? 'Confirmer et payer ${formatMoney(total)}'
                      : 'Confirmer',
                  expand: true,
                  onPressed: confirmation.isSubmitting || missingPrices ? null : _confirm,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// « 1er décembre », « 4 décembre ».
String _dayOfMonth(DateTime date) => '${date.day == 1 ? '1er' : date.day} ${DateFormat('MMMM', 'fr').format(date)}';

class _ParticipantCheck extends StatelessWidget {
  const _ParticipantCheck({required this.participant, required this.comes, required this.onTap});

  final Participant participant;
  final bool comes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tariff = participant.priceMissing ? 'Tarif à préciser' : formatParticipantTariff(participant);
    return FocusRing(
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        checkboxScaleFactor: 24 / 18,
        horizontalTitleGap: Valeurs.espace12,
        value: comes,
        onChanged: (_) => onTap(),
        title: Text('${participant.firstName} ${participant.lastName}${participant.isBooker ? ' (vous)' : ''}', style: text.titleMedium),
        subtitle: Text(comes ? tariff : 'ne vient plus', style: text.bodyLarge?.copyWith(color: comes ? Valeurs.couleurEncre : Valeurs.couleurErreur)),
      ),
    );
  }
}
