import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The building blocks of the pages of the reservation journey: the page on the grid, the ticket of a reservation, its
/// dated steps, its status in words.

/// A page of the journey: on the grid, at most [maxWidth] wide, then the footer. [bottomBar] stays at the bottom.
/// [title] names the page in the browser tab, see [PublicPage.title].
class TunnelPage extends StatelessWidget {
  const TunnelPage({super.key, required this.children, this.maxWidth = Valeurs.pageLargeur, this.bottomBar, this.title});

  final List<Widget> children;
  final double maxWidth;
  final Widget? bottomBar;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      title: title,
      bottomBar: bottomBar,
      children: [
        SizedBox(height: PublicLayout.isWide(context) ? Valeurs.espace16 : Valeurs.espace12),
        PublicGrid(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ),
      ],
    );
  }
}

/// A reservation that could not be loaded, and the way back to the others.
class ReservationFailed extends StatelessWidget {
  const ReservationFailed({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => TunnelPage(
    children: [
      BackLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
      const SizedBox(height: Valeurs.espace8),
      Message(
        'Vérifiez votre connexion, puis réessayez.',
        title: 'Impossible de charger cette réservation',
        kind: MessageKind.error,
        action: onRetry == null ? null : OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
      ),
    ],
  );
}

/// The upper half of the ticket of a reservation: when, what, where and with whom.
class TicketRamble extends StatelessWidget {
  const TicketRamble({super.key, required this.title, required this.date, required this.place, required this.ramble});

  final String title;
  final DateTime? date;
  final String? place;

  /// Gives the guides, once it is loaded.
  final Ramble? ramble;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final guides = ramble?.guides ?? const [];
    final where = [?place, if (guides.isNotEmpty) 'avec ${guideNames(guides)}'].where((part) => part.isNotEmpty).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (date != null) TicketDate(dateAndHour(date!)),
        Text(title, style: text.titleMedium),
        if (where.isNotEmpty) Text(capitalized(where), style: text.bodyLarge),
      ],
    );
  }
}

/// The ticket of [reservation], already booked: when, what and where, then on the stub each participant with their
/// tariff, the [total] and what is told [after] it. Without button: nothing is asked here.
class ReservationTicket extends StatelessWidget {
  const ReservationTicket({super.key, required this.reservation, required this.ramble, required this.total, this.after = const []});

  final Reservation reservation;
  final Ramble? ramble;

  /// « Total estimé », « Total ».
  final String total;
  final List<Widget> after;

  @override
  Widget build(BuildContext context) => Ticket(
    top: TicketRamble(
      title: reservation.ramble?.title ?? ramble?.title ?? 'Votre balade',
      date: (reservation.ramble?.date ?? ramble?.date)?.toLocal(),
      place: meetingPointOf(ramble) ?? reservation.ramble?.location,
      ramble: ramble,
    ),
    stub: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final participant in reservation.participants) ParticipantAmount(participant: participant),
        AmountLine(label: total, amount: formatReservationAmount(reservation), strong: true),
        ...after,
        const SizedBox(height: Valeurs.espace8),
        Text('Réservation n°\u00a0${reservation.id}', style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

/// « Claire Martin, adulte » and the amount of the tariff.
class ParticipantAmount extends StatelessWidget {
  const ParticipantAmount({super.key, required this.participant});

  final Participant participant;

  @override
  Widget build(BuildContext context) {
    final tariff = participant.priceLabel.trim();
    return AmountLine(
      label: ['${participant.firstName} ${participant.lastName}', if (tariff.isNotEmpty && !participant.priceMissing) tariff.toLowerCase()].join(', '),
      amount: participant.priceMissing ? 'Tarif à préciser' : formatEuros(participant.priceAmount),
    );
  }
}

/// One step of « La suite »: when, what, and whether it is done.
typedef TunnelStep = ({String when, String what, bool done});

/// The steps of a reservation, numbered: a check once done, yellow for the [current] one, only when the person can act
/// today.
class StepsTimeline extends StatelessWidget {
  const StepsTimeline({super.key, required this.steps, this.current});

  final List<TunnelStep> steps;
  final int? current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = MediaQuery.textScalerOf(context).scale(36).clamp(36.0, 56.0);
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Valeurs.espace24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: step.done ? 'Fait' : (i == current ? 'À vous' : 'Étape ${i + 1}'),
                  excludeSemantics: true,
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: step.done
                          ? Valeurs.couleurVert
                          : i == current
                          ? Valeurs.couleurJaune
                          : Valeurs.couleurSurface,
                      border: Border.all(color: !step.done && i == current ? Valeurs.couleurEncre : Valeurs.couleurVert, width: 2),
                    ),
                    child: step.done
                        ? const Icon(LucideIcons.check, size: 20, color: Valeurs.couleurSurface)
                        : FittedBox(
                            child: Text(
                              '${i + 1}',
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                                color: i == current ? Valeurs.couleurEncre : Valeurs.couleurVert,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: Valeurs.espace16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: Valeurs.espace4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(step.when, style: text.titleMedium),
                        Text(step.what, style: text.bodyLarge),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// « Samedi 19 décembre à 10h ».
String dateAndHour(DateTime date) => '${dayLong(date)} à ${hourOf(date)}';

/// « 19 décembre ».
String dayAndMonth(DateTime date) => dayLong(date).split(' ').skip(1).join(' ');

/// « 3 personnes », « 1 personne ».
String peopleCount(int count) => count > 1 ? '$count personnes' : '1 personne';

/// « 3 participants », « 1 participant ».
String participantsCount(int count) => count > 1 ? '$count participants' : '1 participant';

/// The status of a reservation in words, mixing where it stands and what is left to do: yellow only when the booker can
/// confirm now.
class BookingStatusText extends StatelessWidget {
  const BookingStatusText({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) => StatusText(
    status.label,
    tone: switch (status) {
      BookingStatus.toConfirmNow => StatusTone.yours,
      BookingStatus.toConfirm || BookingStatus.waitingList => StatusTone.plain,
      BookingStatus.toPay => StatusTone.soon,
      BookingStatus.confirmed || BookingStatus.paid => StatusTone.good,
      BookingStatus.cancelled => StatusTone.over,
    },
  );
}

/// A page of the booker asked signed out: [message], and the login that comes back to [redirection].
class SignInInvite extends StatelessWidget {
  const SignInInvite({super.key, required this.title, required this.message, required this.redirection});

  final String title;
  final String message;
  final String redirection;

  @override
  Widget build(BuildContext context) => PublicPage(
    title: title,
    children: [
      SizedBox(height: PublicLayout.top(context)),
      PublicGrid(
        child: Align(
          alignment: Alignment.centerLeft,
          child: EmptyState(
            living: Living.wagtail,
            pose: Pose.loupe,
            title: message,
            message: 'Un code vous est envoyé par email : pas de mot de passe à retenir.',
            action: CallToActionButton(
              label: 'Se connecter',
              onPressed: () => context.go(Uri(path: '/connexion', queryParameters: {'redirection': redirection}).toString()),
            ),
          ),
        ),
      ),
    ],
  );
}
