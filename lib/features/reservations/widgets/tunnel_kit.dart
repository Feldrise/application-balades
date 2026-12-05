import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/charte.dart';
import 'package:balade/features/reservations/booking_progress.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The building blocks of the pages of the reservation journey, charter A2: the page on the grid, its title, the two
/// columns of desktop, the panels and ticket-like boxes, the notices, the amounts and the dated steps.

/// A page of the journey: on the grid, at most [maxWidth] wide, then the footer. [bottomBar] stays at the bottom.
/// [title] names the page in the browser tab, see [PublicPage.title].
class TunnelPage extends StatelessWidget {
  const TunnelPage({super.key, required this.children, this.maxWidth = 1160, this.bottomBar, this.title});

  final List<Widget> children;
  final double maxWidth;
  final Widget? bottomBar;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    return PublicPage(
      title: title,
      bottomBar: bottomBar,
      children: [
        SizedBox(height: wide ? 40 : 20),
        PublicGrid(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
            ),
          ),
        ),
      ],
    );
  }
}

/// « ← Ma réservation »: back to the page before, in shadow green.
class BackLink extends StatelessWidget {
  const BackLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A 48 px target: the space below shrinks by as much as the target grows
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: FocusRing(
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_back, size: 18, color: Charte.shadowGreen),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14.5, color: Charte.shadowGreen)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The title of a page of the journey: an overline, the title, an optional intro.
class TunnelTitle extends StatelessWidget {
  const TunnelTitle({super.key, required this.overline, required this.title, this.intro});

  final String overline;
  final String title;
  final String? intro;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Overline(overline),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          headingLevel: 1,
          child: Text(
            title,
            style: text.displaySmall?.copyWith(fontSize: wide ? 38 : 27, color: Charte.ink),
          ),
        ),
        if (intro != null) ...[
          const SizedBox(height: 10),
          Text(
            intro!,
            style: text.bodyLarge?.copyWith(fontSize: wide ? 17 : 15.5, color: Charte.muted),
          ),
        ],
      ],
    );
  }
}

/// Two columns on desktop, the content then an aside 380 px wide; one column on a phone, the aside first when
/// [asideFirst], else after the content.
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.main, required this.aside, this.asideFirst = false});

  final List<Widget> main;
  final Widget aside;
  final bool asideFirst;

  @override
  Widget build(BuildContext context) {
    if (!PublicLayout.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (asideFirst) ...[aside, const SizedBox(height: 28)],
          ...main,
          if (!asideFirst) ...[const SizedBox(height: 32), aside],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: main),
        ),
        const SizedBox(width: 48),
        SizedBox(width: 380, child: aside),
      ],
    );
  }
}

/// A white panel with rounded corners and a soft shadow, or a flat [color] panel (pale green for the meeting point).
class TunnelPanel extends StatelessWidget {
  const TunnelPanel({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.color = Charte.surface});

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: color == Charte.surface ? [BoxShadow(color: Charte.panelShadow.withAlpha(0x14), blurRadius: 24, offset: const Offset(0, 8))] : null,
      ),
      child: child,
    );
  }
}

/// A cream box with a dashed ochre border, like the ticket of the gift voucher: recaps and what is to do now.
class TicketBox extends StatelessWidget {
  const TicketBox({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorder(color: Charte.ochre, radius: 20),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(color: Charte.cream, borderRadius: BorderRadius.circular(20)),
        child: child,
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(1), Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => oldDelegate.color != color;
}

enum NoticeKind { info, warning, error, done }

/// A short message in a tinted box: information, warning (waiting list, deadline), error, or something done.
class TunnelNotice extends StatelessWidget {
  const TunnelNotice(this.message, {super.key, this.kind = NoticeKind.info, this.icon});

  final String message;
  final NoticeKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, defaultIcon) = switch (kind) {
      NoticeKind.info => (Charte.paleGreen, Charte.shadowGreen, Icons.info_outline),
      NoticeKind.warning => (Charte.cream, Charte.ochreText, Icons.hourglass_top),
      NoticeKind.error => (Charte.palePink, Charte.darkRed, Icons.error_outline),
      NoticeKind.done => (Charte.paleGreen, Charte.shadowGreen, Icons.check_circle_outline),
    };
    // An error is announced by screen readers as soon as it shows
    return Semantics(
      liveRegion: kind == NoticeKind.error,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? defaultIcon, size: 19, color: foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.5, color: kind == NoticeKind.error ? Charte.darkRed : Charte.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of a block of a page: « Combien êtes-vous ? », « Qui vient ».
class BlockTitle extends StatelessWidget {
  const BlockTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = Semantics(header: true, headingLevel: 2, child: Text(text, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 19)));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: trailing == null
          ? title
          : Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, children: [title, trailing!]),
    );
  }
}

/// A hairline between rows.
class Filet extends StatelessWidget {
  const Filet({super.key, this.vertical = 16});

  final double vertical;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: vertical),
    child: const Divider(height: 1, color: Charte.line),
  );
}

/// A label and an amount on one line; [strong] for a total.
class AmountLine extends StatelessWidget {
  const AmountLine({super.key, required this.label, required this.amount, this.strong = false, this.color});

  final String label;
  final String amount;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = strong
        ? text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: color ?? Charte.ink)
        : text.bodyMedium?.copyWith(color: color ?? Charte.ink);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(amount, style: style),
        ],
      ),
    );
  }
}

/// An underlined link that acts on the page: « Modifier », « Retirer », « + Ajouter des participants ».
class ActionLink extends StatelessWidget {
  const ActionLink(this.label, {super.key, required this.onTap, this.color = Charte.shadowGreen});

  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // A 48 px target, the text centred in it: links side by side stay apart
    return FocusRing(
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontSize: 14.5, color: color, decoration: TextDecoration.underline, decorationColor: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One step of « La suite »: when, what, and whether it is done.
typedef TunnelStep = ({String when, String what, bool done});

/// The steps of a reservation, numbered, joined by a line; [current] is the step to do now, in yellow.
class StepsTimeline extends StatelessWidget {
  const StepsTimeline({super.key, required this.steps, this.current});

  final List<TunnelStep> steps;
  final int? current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: step.done ? Charte.shadowGreen : (i == current ? Charte.yellow : Charte.surface),
                          border: Border.all(color: step.done ? Charte.shadowGreen : (i == current ? Charte.ink : Charte.line), width: 2),
                        ),
                        child: step.done
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : Center(
                                child: Text(
                                  '${i + 1}',
                                  style: text.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w900, color: i == current ? Charte.ink : Charte.muted),
                                ),
                              ),
                      ),
                      if (i < steps.length - 1) Expanded(child: Container(width: 2, color: step.done ? Charte.shadowGreen : Charte.line)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < steps.length - 1 ? 18 : 0, top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.when,
                          style: text.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.6, color: i == current ? Charte.ink : Charte.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(step.what, style: text.bodyMedium?.copyWith(color: step.done ? Charte.muted : Charte.ink)),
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

/// The cover of a balade, with its date in a pill, greyed for a past or cancelled reservation.
class RambleThumb extends StatelessWidget {
  const RambleThumb({super.key, required this.ramble, this.width = 112, this.height = 84, this.grey = false});

  final Ramble? ramble;
  final double width;
  final double height;
  final bool grey;

  @override
  Widget build(BuildContext context) {
    final ramble = this.ramble;
    Widget cover = SizedBox(
      width: width,
      height: height,
      child: ramble == null
          ? DecoratedBox(
              decoration: BoxDecoration(color: Charte.paleGreen, borderRadius: BorderRadius.circular(12)),
            )
          : RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(12)),
    );
    if (grey) {
      cover = ColorFiltered(
        colorFilter: const ColorFilter.matrix([0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0, 0, 0, 0.6, 0]),
        child: cover,
      );
    }
    final date = ramble?.localDate;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          cover,
          if (date != null) Positioned(left: 6, top: 6, child: DateStamp(date: date)),
        ],
      ),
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

/// The status of a reservation in a pill, mixing where it stands and what is left to do: yellow to confirm now,
/// cream when still to confirm or to pay, pale green when confirmed, grey in the waiting list, pale pink cancelled.
class BookingStatusPill extends StatelessWidget {
  const BookingStatusPill({super.key, required this.status, this.size = 12.5});

  final BookingStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = switch (status) {
      BookingStatus.toConfirmNow => (Charte.ink, Charte.yellow, Icons.notifications_active_outlined),
      BookingStatus.toConfirm => (Charte.ochreText, Charte.cream, Icons.schedule),
      BookingStatus.toPay => (Charte.ochreText, Charte.cream, Icons.credit_card),
      BookingStatus.confirmed || BookingStatus.paid => (Charte.shadowGreen, Charte.paleGreen, Icons.check_circle_outline),
      BookingStatus.waitingList => (Charte.waitingText, Charte.waitingBackground, Icons.hourglass_top),
      BookingStatus.cancelled => (Charte.darkRed, Charte.palePink, Icons.block),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: size + 3, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: 0, color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// A page of the booker asked signed out: [message], and the login that comes back to [redirection].
class SignInInvite extends StatelessWidget {
  const SignInInvite({super.key, required this.title, required this.message, required this.redirection});

  final String title;
  final String message;
  final String redirection;

  @override
  Widget build(BuildContext context) {
    return TunnelPage(
      maxWidth: 680,
      title: title,
      children: [
        TunnelTitle(overline: 'Votre espace', title: title),
        const SizedBox(height: 24),
        TunnelPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                'Un code vous est envoyé par email : pas de mot de passe à retenir.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Charte.muted),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => GoRouter.of(context).go(Uri(path: '/connexion', queryParameters: {'redirection': redirection}).toString()),
                icon: const Icon(Icons.login),
                label: const Text('Se connecter'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
