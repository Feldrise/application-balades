import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/reservations_management/admin_reservation_messages.dart';
import 'package:balade/features/admin/reservations_management/status_change/reservation_status_change.dart';
import 'package:balade/features/admin/reservations_management/widgets/booker_contact_buttons.dart';
import 'package:balade/features/admin/reservations_management/widgets/managed_participant_row.dart';
import 'package:balade/features/admin/reservations_management/widgets/recredit_dialog.dart';
import 'package:balade/features/admin/reservations_management/widgets/reservation_edit_dialog.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Opens the detail of a reservation in a bottom sheet: participants, payment, dates, contact, « Changer le statut »,
/// and the edit and delete actions as before the redesign.
///
/// [onChanged] is called once the reservation changed (status, participants) or was deleted, so that the caller reloads.
/// [onOpenRamble], when given, adds « Ouvrir la feuille de balade ».
Future<void> showReservationDetailSheet(BuildContext context, {required Reservation reservation, required VoidCallback onChanged, VoidCallback? onOpenRamble}) {
  return showManagementBottomSheet<void>(
    context: context,
    title: bookerName(reservation),
    subtitle: reservation.contactEmail,
    builder: (context) => _ReservationDetail(reservation: reservation, onChanged: onChanged, onOpenRamble: onOpenRamble),
  );
}

class _ReservationDetail extends ConsumerWidget {
  const _ReservationDetail({required this.reservation, required this.onChanged, this.onOpenRamble});

  final Reservation reservation;
  final VoidCallback onChanged;
  final VoidCallback? onOpenRamble;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final df = DateFormat('dd/MM/yyyy HH:mm');
    final permission = ref.watch(permissionProvider);
    final isAdmin = permission?.isAdmin() == true;
    final canEdit = isAdmin || permission?.canUpdateRegistrationDetails() == true || canChangeReservationStatus(permission);
    final canDelete = isAdmin || permission?.canManageRegistration() == true;

    void changed() {
      Navigator.of(context).pop();
      onChanged();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ReservationStatusBadge(status: reservation.status),
            const SizedBox(width: 10),
            Expanded(child: Text(formatReservationPayment(reservation), style: theme.textTheme.bodyMedium)),
            BookerContactButtons(reservation: reservation),
          ],
        ),
        if (reservation.contactPhone?.isNotEmpty ?? false) Text(reservation.contactPhone!, style: theme.textTheme.bodySmall),
        if (reservation.ramble != null) ...[
          const SizedBox(height: 12),
          const _Part('Balade'),
          const SizedBox(height: 4),
          Text(reservation.ramble!.title, style: theme.textTheme.bodyMedium),
          if (reservation.ramble!.date != null)
            Text(
              '${DateFormat('d MMMM yyyy', 'fr').format(reservation.ramble!.date!.toLocal())}, ${hourOf(reservation.ramble!.date!.toLocal())}',
              style: theme.textTheme.bodySmall,
            ),
        ],
        const SizedBox(height: 12),
        _Part('Participants, ${reservation.participants.length}'),
        for (final participant in reservation.participants) ManagedParticipantRow(participant: participant, dense: false),
        if (_PaymentParts.hasParts(reservation)) ...[
          const SizedBox(height: 12),
          _PaymentParts(
            reservation: reservation,
            onRecredit: permission?.isGuide() == true || permission?.canManagePayments() == true ? (use) => _recredit(context, use, changed) : null,
          ),
        ],
        const SizedBox(height: 12),
        const _Part('Dates'),
        const SizedBox(height: 4),
        Text('Réservée le ${df.format(reservation.createdAt)}', style: theme.textTheme.bodySmall),
        if (reservation.confirmationDeadline != null) Text('À confirmer avant le ${df.format(reservation.confirmationDeadline!)}', style: theme.textTheme.bodySmall),
        if (reservation.confirmationDate != null) Text('Confirmée le ${df.format(reservation.confirmationDate!)}', style: theme.textTheme.bodySmall),
        if (reservation.cancellationDate != null) Text('Annulée le ${df.format(reservation.cancellationDate!)}', style: theme.textTheme.bodySmall),
        if (reservation.cancellationReason?.isNotEmpty ?? false) Text('Motif : ${reservation.cancellationReason}', style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChangeStatusButton(reservation: reservation, onChanged: (_) => changed()),
            if (canEdit)
              OutlinedButton.icon(
                onPressed: () async {
                  final saved = await showDialog<Reservation>(
                    context: context,
                    builder: (context) => ReservationEditDialog(reservation: reservation),
                  );
                  if (saved != null && context.mounted) changed();
                },
                icon: const Icon(LucideIcons.pencil),
                label: const Text('Modifier'),
              ),
            if (onOpenRamble != null)
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenRamble!();
                },
                icon: const Icon(LucideIcons.clipboardList),
                label: const Text('Ouvrir la feuille de balade'),
              ),
            if (canDelete)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Valeurs.couleurErreur, iconColor: Valeurs.couleurErreur),
                onPressed: () => _delete(context, ref, changed),
                icon: const Icon(LucideIcons.trash2),
                label: const Text('Supprimer'),
              ),
          ],
        ),
      ],
    );
  }

  /// Recredits the use once the guide chose the amount, and reloads the reservation.
  Future<void> _recredit(BuildContext context, ReservationGiftVoucherUse use, VoidCallback changed) async {
    final messenger = ScaffoldMessenger.of(context);
    final recredited = await showDialog<int>(
      context: context,
      builder: (context) => RecreditDialog(reservation: reservation, use: use),
    );
    if (recredited == null || !context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text('${formatMoney(recredited)} recrédités sur le bon')));
    changed();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, VoidCallback changed) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la réservation ?'),
        content: Text('Supprimer la réservation de ${bookerName(reservation)} ? Les places qu\'elle occupe iront à la liste d\'attente.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Retour')),
          FilledButton(style: dangerButtonStyle, onPressed: () => Navigator.of(context).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    final token = ref.read(authenticationProvider)?.token;
    if (confirmed != true || token == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(reservationsServiceProvider).deleteReservation(reservation.id, token: token);
      messenger.showSnackBar(const SnackBar(content: Text('Réservation supprimée')));
      if (context.mounted) changed();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Erreur : ${adminReservationErrorMessage(e)}')));
    }
  }
}

/// The name of a part of the detail.
class _Part extends StatelessWidget {
  const _Part(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(header: true, child: Text(label, style: Theme.of(context).textTheme.titleMedium));
}

/// What the reservation paid by card, by gift voucher and by offered voucher, apart, with the uses of the vouchers.
class _PaymentParts extends StatelessWidget {
  const _PaymentParts({required this.reservation, this.onRecredit});

  final Reservation reservation;

  /// Recredits a use, null when the account cannot.
  final ValueChanged<ReservationGiftVoucherUse>? onRecredit;

  static bool hasParts(Reservation reservation) =>
      reservation.amountPaidByCard + reservation.amountPaidByGiftVoucher + reservation.amountPaidByOfferedVoucher > 0 || reservation.giftVoucherUses.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget part(String label, int amount) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(formatMoney(amount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Part('Paiement'),
        if (reservation.amountPaidByCard > 0) part('Carte bancaire', reservation.amountPaidByCard),
        if (reservation.amountPaidByGiftVoucher > 0) part('Bon cadeau', reservation.amountPaidByGiftVoucher),
        if (reservation.amountPaidByOfferedVoucher > 0) part('Bon offert', reservation.amountPaidByOfferedVoucher),
        if (reservation.amountDue > 0) part('Reste à payer', reservation.amountDue),
        for (final use in reservation.giftVoucherUses)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${giftVoucherKindLabel(use.kind)} ${use.code}', style: theme.textTheme.bodySmall),
                    Text(_paidByUse(use), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (onRecredit != null && use.netAmount > 0) TextButton(onPressed: () => onRecredit!(use), child: const Text('Recréditer')),
            ],
          ),
      ],
    );
  }

  /// What a use still pays, and how, e.g. « Payé 15 € : 23 € moins 8 € recrédité ».
  static String _paidByUse(ReservationGiftVoucherUse use) {
    final paid = 'Payé ${formatMoney(use.netAmount)}';
    if (use.recreditedAmount == 0) return paid;
    return '$paid : ${formatMoney(use.amount)} moins ${formatMoney(use.recreditedAmount)} recrédité';
  }
}
