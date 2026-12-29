import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/admin/design/management_table.dart';
import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// Short label of a reservation status, as the management area shows it.
String reservationStatusLabel(ReservationStatus? status) => switch (status) {
  ReservationStatus.confirmed => 'Confirmée',
  ReservationStatus.pending => 'À confirmer',
  ReservationStatus.waitingList => 'Liste d\'attente',
  ReservationStatus.cancelled => 'Annulée',
  null => 'Inconnu',
};

/// Only a reservation to confirm waits for an action.
StatusTone reservationStatusTone(ReservationStatus? status) => switch (status) {
  ReservationStatus.confirmed => StatusTone.good,
  ReservationStatus.pending => StatusTone.yours,
  ReservationStatus.waitingList || null => StatusTone.plain,
  ReservationStatus.cancelled => StatusTone.over,
};

/// The status of a reservation, in words. With [onTap] it is a button, marked by a ▾, that changes the status.
class ReservationStatusBadge extends StatelessWidget {
  const ReservationStatusBadge({super.key, required this.status, this.onTap});

  /// The status as the API gives it (`confirmed`, `pending`, `waiting_list`, `cancelled`).
  final String status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final parsed = ReservationStatus.tryParse(status);
    final label = reservationStatusLabel(parsed);
    final tone = reservationStatusTone(parsed);
    if (onTap == null) return StatusText(label, tone: tone, dense: true);

    final waiting = tone == StatusTone.yours;
    const corners = BorderRadius.all(Radius.circular(Valeurs.coinVignette));
    return Semantics(
      container: true,
      button: true,
      label: '$label, changer le statut',
      child: FocusRing(
        gap: 0,
        child: Material(
          color: waiting ? Valeurs.couleurJaune : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: waiting ? const BorderSide(color: Valeurs.couleurEncre, width: 2) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Valeurs.pageCible),
                child: Padding(
                  // Without a background, the word starts on the edge of its column
                  padding: EdgeInsets.only(left: waiting ? Valeurs.espace8 : 0, right: Valeurs.espace4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: CleanBreaks(
                          child: Text(label, style: TableText.name(context)?.copyWith(color: tone.color)),
                        ),
                      ),
                      const SizedBox(width: Valeurs.espace4),
                      Icon(LucideIcons.chevronDown, size: 16, color: tone.color),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
