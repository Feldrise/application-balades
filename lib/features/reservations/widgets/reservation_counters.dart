import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// « Combien êtes-vous ? »: one +/− counter per tariff with its price, or a single « Personnes » counter. The counters
/// alone set the tariff of each participant.
class DraftCounters extends StatelessWidget {
  const DraftCounters({super.key, required this.draft, required this.onIncrement, required this.onDecrement});

  final ReservationDraft draft;
  final void Function(String priceLabel) onIncrement;
  final void Function(String priceLabel) onDecrement;

  @override
  Widget build(BuildContext context) {
    if (!draft.hasTariffChoice) {
      final label = draft.prices.isEmpty ? '' : draft.prices.first.label;
      return _CounterRow(
        title: 'Personnes',
        subtitle: draft.prices.isEmpty ? null : formatEuros(draft.prices.first.amount),
        count: draft.total,
        onIncrement: draft.canIncrement ? () => onIncrement(label) : null,
        onDecrement: draft.canDecrement(label) ? () => onDecrement(label) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, price) in draft.prices.indexed) ...[
          if (i > 0) const Divider(height: 1),
          _CounterRow(
            title: price.label,
            subtitle: formatEuros(price.amount),
            count: draft.countFor(price.label),
            onIncrement: draft.canIncrement ? () => onIncrement(price.label) : null,
            onDecrement: draft.canDecrement(price.label) ? () => onDecrement(price.label) : null,
          ),
        ],
      ],
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({required this.title, required this.count, this.subtitle, this.onIncrement, this.onDecrement});

  final String title;
  final String? subtitle;
  final int count;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tariff = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium),
        if (subtitle != null) Text(subtitle!, style: text.bodyLarge),
      ],
    );
    final counter = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RoundButton(icon: LucideIcons.minus, tooltip: 'Retirer une personne ($title)', onTap: onDecrement),
        Semantics(
          liveRegion: true,
          child: SizedBox(
            width: MediaQuery.textScalerOf(context).scale(40) + Valeurs.espace16,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(fontSize: Valeurs.texte20, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        _RoundButton(icon: LucideIcons.plus, tooltip: 'Ajouter une personne ($title)', onTap: onIncrement),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Valeurs.espace12),
      child: LayoutBuilder(
        // With a large text, the counter goes under its tariff
        builder: (context, constraints) => constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 240
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tariff,
                  const SizedBox(height: Valeurs.espace8),
                  counter,
                ],
              )
            : Row(
                children: [
                  Expanded(child: tariff),
                  const SizedBox(width: Valeurs.espace16),
                  counter,
                ],
              ),
      ),
    );
  }
}

/// A round button of a counter, outlined in dashes at the limit.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    T whenDisabled<T>(Set<WidgetState> states, T disabled, T enabled) => states.contains(WidgetState.disabled) ? disabled : enabled;
    return FocusRing(
      borderRadius: BorderRadius.circular(24),
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
        style:
            IconButton.styleFrom(
              foregroundColor: Valeurs.couleurVert,
              disabledForegroundColor: Valeurs.couleurTexteSecond,
              backgroundColor: Valeurs.couleurSurface,
              fixedSize: const Size(48, 48),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(color: whenDisabled(states, Valeurs.couleurTexteSecond, Valeurs.couleurVert), width: 2),
              ),
              shape: WidgetStateProperty.resolveWith((states) => whenDisabled<OutlinedBorder>(states, const DashedCircleBorder(), const CircleBorder())),
            ),
      ),
    );
  }
}
