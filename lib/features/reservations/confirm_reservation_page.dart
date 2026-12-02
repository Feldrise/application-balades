import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:balade/themes/charte.dart';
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
      loading: () => const _Loading(),
      error: (_, _) => TunnelPage(
        children: [
          BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
          const TunnelNotice('Impossible de charger cette réservation.', kind: NoticeKind.error),
        ],
      ),
      data: (reservation) => _ConfirmForm(reservation: reservation),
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

class _ConfirmForm extends ConsumerStatefulWidget {
  const _ConfirmForm({required this.reservation});

  final Reservation reservation;

  @override
  ConsumerState<_ConfirmForm> createState() => _ConfirmFormState();
}

class _ConfirmFormState extends ConsumerState<_ConfirmForm> {
  /// The participants who no longer come, by id.
  final _away = <int>{};
  bool _isSubmitting = false;

  /// Set once confirmed: the page leaves for the payment, not for the detail.
  bool _done = false;
  String? _error;

  Reservation get _reservation => widget.reservation;

  @override
  void initState() {
    super.initState();
    _leaveWhenNotToConfirm();
  }

  @override
  void didUpdateWidget(_ConfirmForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _away.removeWhere((id) => !_reservation.participants.any((p) => p.id == id));
    _leaveWhenNotToConfirm();
  }

  void _leaveWhenNotToConfirm() {
    if (_done || canConfirm(_reservation, now: ref.read(reservationClockProvider)())) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_done) context.go('/mes-reservations/${_reservation.id}');
    });
  }

  List<Participant> get _coming => [
    for (final p in _reservation.participants)
      if (!_away.contains(p.id)) p,
  ];

  int get _total => _coming.fold(0, (sum, p) => sum + (p.priceAmount * 100).round());

  void _toggle(Participant participant) {
    setState(() {
      if (_away.remove(participant.id)) return;
      if (_coming.length > 1) _away.add(participant.id);
    });
  }

  Future<void> _confirm() async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final service = ref.read(reservationsServiceProvider);
    try {
      for (final id in [..._away]) {
        await service.removeParticipant(_reservation.id, id, token: token);
      }
      final confirmed = await service.confirmReservation(_reservation.id, token: token);
      _done = true;
      ref.invalidate(userReservationsProvider);
      ref.invalidate(reservationProvider);
      if (!mounted) return;

      if (confirmed.payment != null) {
        context.go(reservationPaymentLocation(_reservation.id), extra: confirmed.payment);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(confirmed.paymentUnavailable ? 'Réservation confirmée. $kPaymentUnavailableMessage' : 'Réservation confirmée')));
        context.go('/mes-reservations/${_reservation.id}');
      }
    } on ReservationException catch (e) {
      ref.invalidate(reservationProvider(_reservation.id));
      if (mounted) setState(() => _error = reservationErrorMessage(e));
    } catch (_) {
      if (mounted) setState(() => _error = 'Impossible de joindre le serveur. Réessayez dans un instant.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(reservationRambleProvider(_reservation.rambleId)).valueOrNull;
    final pays = (ramble?.paymentEnabled ?? false) && _total > 0;
    final date = (_reservation.ramble?.date ?? ramble?.date)?.toLocal();
    final deadline = confirmationDeadline(_reservation)?.toLocal();
    final missingPrices = _coming.any((p) => p.priceMissing);
    final onPressed = _isSubmitting || missingPrices ? null : _confirm;
    final button = CallToActionButton(label: pays ? 'Confirmer et payer ${formatMoney(_total)}' : 'Confirmer', expand: !wide, onPressed: onPressed);

    final main = <Widget>[
      for (final participant in _reservation.participants)
        _ParticipantCheck(participant: participant, comes: !_away.contains(participant.id), onTap: () => _toggle(participant)),
      const Filet(),
      AmountLine(label: pays ? 'À payer' : 'Total', amount: formatMoney(_total), strong: true),
      if (missingPrices) ...[
        const SizedBox(height: 12),
        const TunnelNotice(
          'Le tarif de certains participants est inconnu : précisez-le depuis votre réservation avant de confirmer.',
          kind: NoticeKind.warning,
        ),
        ActionLink('Préciser les tarifs', onTap: () => context.go('/mes-reservations/${_reservation.id}')),
      ],
      if (_error != null) ...[const SizedBox(height: 12), TunnelNotice(_error!, kind: NoticeKind.error)],
      const SizedBox(height: 20),
      if (!wide) ...[button, const SizedBox(height: 14)],
      if (deadline != null)
        TunnelNotice(
          'Sans confirmation avant le ${dayAndMonth(deadline)} à ${hourOf(deadline)}, la réservation est annulée et ses places libérées.',
          kind: NoticeKind.warning,
        ),
    ];

    return TunnelPage(
      children: [
        BackLink(label: 'Ma réservation', onTap: () => context.go('/mes-reservations/${_reservation.id}')),
        TunnelTitle(
          overline: 'Confirmation',
          title: date == null ? 'Qui vient ?' : 'Qui vient le ${_dayOfMonth(date)} ?',
          intro: 'Décochez ceux qui ne viennent plus${pays ? ' : vous ne payez que pour les présents' : ''}.',
        ),
        SizedBox(height: wide ? 32 : 20),
        TwoColumns(
          main: main,
          aside: TunnelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RambleThumb(ramble: ramble, width: 96, height: 72),
                    const SizedBox(width: 14),
                    Expanded(child: Text(_reservation.ramble?.title ?? ramble?.title ?? 'Balade', style: text.titleLarge)),
                  ],
                ),
                if (date != null) ...[const SizedBox(height: 12), Text(dateAndHour(date), style: text.bodyMedium)],
                if (wide) ...[const SizedBox(height: 18), SizedBox(width: double.infinity, child: button)],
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
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: comes,
      onChanged: (_) => onTap(),
      title: Text('${participant.firstName} ${participant.lastName}${participant.isBooker ? ' (vous)' : ''}', style: text.bodyLarge),
      subtitle: Text(comes ? tariff : 'ne vient plus', style: text.bodySmall?.copyWith(color: comes ? Charte.muted : Charte.darkRed)),
    );
  }
}
