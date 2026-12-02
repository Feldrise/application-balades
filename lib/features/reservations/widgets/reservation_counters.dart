import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/charte.dart';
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
      children: [
        for (final (i, price) in draft.prices.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Charte.line),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                if (subtitle != null) Text(subtitle!, style: text.bodySmall),
              ],
            ),
          ),
          _RoundButton(icon: Icons.remove, tooltip: 'Retirer une personne ($title)', onTap: onDecrement),
          SizedBox(
            width: 44,
            child: Text('$count', textAlign: TextAlign.center, style: text.titleLarge),
          ),
          _RoundButton(icon: Icons.add, tooltip: 'Ajouter une personne ($title)', onTap: onIncrement),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: Charte.shadowGreen,
        disabledForegroundColor: Charte.line,
        side: BorderSide(color: enabled ? Charte.shadowGreen : Charte.line, width: 2),
        fixedSize: const Size(40, 40),
      ),
    );
  }
}
