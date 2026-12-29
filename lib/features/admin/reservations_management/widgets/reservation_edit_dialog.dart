import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/reservations_management/admin_reservation_messages.dart';
import 'package:balade/features/admin/reservations_management/providers/admin_reservations_provider.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lets an admin or a guide correct the participants of a reservation. It pops the reservation as saved when something
/// changed. The status changes with « Changer le statut », which confirms its consequences and tells the booker.
class ReservationEditDialog extends ConsumerStatefulWidget {
  const ReservationEditDialog({super.key, required this.reservation});

  final Reservation reservation;

  @override
  ConsumerState<ReservationEditDialog> createState() => _ReservationEditDialogState();
}

class _ParticipantEdit {
  _ParticipantEdit(this.participant)
    : firstName = TextEditingController(text: participant.firstName),
      lastName = TextEditingController(text: participant.lastName),
      priceLabel = participant.priceLabel;

  final Participant participant;
  final TextEditingController firstName;
  final TextEditingController lastName;
  String priceLabel;

  void dispose() {
    firstName.dispose();
    lastName.dispose();
  }
}

class _ReservationEditDialogState extends ConsumerState<ReservationEditDialog> {
  late final List<_ParticipantEdit> _participants = widget.reservation.participants.map(_ParticipantEdit.new).toList();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    for (final participant in _participants) {
      participant.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reservation = widget.reservation;
    final ramble = ref.watch(reservationRambleProvider(reservation.rambleId)).valueOrNull;
    final name = bookerName(reservation);

    return AlertDialog(
      title: Text('Réservation de $name'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(reservation.contactEmail, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (reservation.ramble != null) Text(reservation.ramble!.title, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              Text('Participants', style: theme.textTheme.titleSmall),
              if (reservation.hasSuccessfulPayment) ...[
                const SizedBox(height: 4),
                Text(
                  'La réservation est payée : les tarifs sont figés, les noms peuvent être corrigés.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 8),
              for (final participant in _participants) _buildParticipant(theme, participant, ramble),
              if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _isLoading ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Enregistrer'),
        ),
      ],
    );
  }

  Widget _buildParticipant(ThemeData theme, _ParticipantEdit edit, Ramble? ramble) {
    final labels = ramble?.prices.map((price) => price.label).toList() ?? const <String>[];
    // A migrated participant can have a tariff the ramble does not propose: it has to be chosen again.
    final tariffs = {...labels, if (edit.priceLabel.isNotEmpty && !labels.contains(edit.priceLabel)) edit.priceLabel}.toList();

    final firstName = ManagementField(
      label: 'Prénom',
      child: TextField(controller: edit.firstName),
    );
    final lastName = ManagementField(
      label: 'Nom',
      child: TextField(controller: edit.lastName),
    );
    final tariff = tariffs.isEmpty
        ? null
        : ManagementField(
            label: 'Tarif',
            child: DropdownButtonFormField<String>(
              style: Theme.of(context).textTheme.bodyLarge,
              icon: const Icon(LucideIcons.chevronDown),
              initialValue: tariffs.contains(edit.priceLabel) ? edit.priceLabel : null,
              isExpanded: true,
              decoration: InputDecoration(helperText: edit.participant.priceMissing ? 'Tarif à préciser' : null),
              items: [
                for (final label in tariffs)
                  DropdownMenuItem(
                    value: label,
                    child: Text(labels.contains(label) ? label : '$label (inconnu)', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: _isLoading ? null : (value) => setState(() => edit.priceLabel = value ?? edit.priceLabel),
            ),
          );

    const gap = SizedBox(width: Valeurs.espace8, height: Valeurs.espace8);
    return Padding(
      padding: const EdgeInsets.only(bottom: Valeurs.espace24),
      // On a phone, the names and the tariff would be cut side by side
      child: ManagementBreakpoints.isPhone(context)
          ? Column(
              children: [
                firstName,
                gap,
                lastName,
                if (tariff != null) ...[gap, tariff],
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: firstName),
                gap,
                Expanded(child: lastName),
                if (tariff != null) ...[gap, Expanded(child: tariff)],
              ],
            ),
    );
  }

  Future<void> _save() async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;

    final service = ref.read(reservationsServiceProvider);
    final reservation = widget.reservation;
    Reservation? saved;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      for (final edit in _participants) {
        final firstName = edit.firstName.text.trim();
        final lastName = edit.lastName.text.trim();
        final changesName = firstName != edit.participant.firstName || lastName != edit.participant.lastName;
        final changesPrice = edit.priceLabel != edit.participant.priceLabel;
        if (!changesName && !changesPrice) continue;

        saved = await service.updateParticipantAsAdmin(
          reservation.id,
          edit.participant.id,
          firstName: firstName != edit.participant.firstName ? firstName : null,
          lastName: lastName != edit.participant.lastName ? lastName : null,
          priceLabel: changesPrice ? edit.priceLabel : null,
          token: token,
        );
      }
    } catch (e) {
      // What was saved before the refusal is shown by the list once it is loaded again.
      if (saved != null) ref.read(adminReservationsProvider.notifier).refreshReservation(saved);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = adminReservationErrorMessage(e);
        });
      }
      return;
    }

    if (saved != null) ref.read(adminReservationsProvider.notifier).refreshReservation(saved);
    if (mounted) {
      Navigator.of(context).pop(saved);
      if (saved != null) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Réservation mise à jour')));
    }
  }
}
