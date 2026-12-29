import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final debtDay = DateFormat('dd/MM/yyyy');

/// The label of a section of the gift voucher debts, e.g. « À REVERSER ».
class DebtSectionLabel extends StatelessWidget {
  const DebtSectionLabel(this.label, {super.key, this.note});

  final String label;

  /// Told under the label, e.g. that the section is left out of the total.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: Valeurs.couleurVert, letterSpacing: 0.8, fontWeight: FontWeight.w700),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(note!, style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond)),
            ),
        ],
      ),
    );
  }
}

/// What a line is: its balade, its date and the code of its voucher, an adjustment told as such.
String debtLineDetail(GiftVoucherDebtLine line) => [
  if (line.isAdjustment) 'Recrédit après reversement',
  if (line.rambleDate != null) debtDay.format(line.rambleDate!.toLocal()),
  if (line.code.isNotEmpty) line.code,
].join(' · ');

/// A line of what is owed: its balade, what it is, and its amount, negative for an adjustment.
class DebtLineTile extends StatelessWidget {
  const DebtLineTile({super.key, required this.line});

  final GiftVoucherDebtLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.rambleTitle, style: theme.textTheme.bodyMedium),
                Text(debtLineDetail(line), style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatMoney(line.amount), style: theme.textTheme.bodyMedium?.copyWith(color: line.amount < 0 ? ManagementColors.cancelled : null)),
        ],
      ),
    );
  }
}

/// What a collector owes a guide, or what offered vouchers paid him: [title], the total and the lines.
class GuideBalancePanel extends StatelessWidget {
  const GuideBalancePanel({super.key, required this.title, required this.balance, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final GiftVoucherGuideBalance balance;

  /// Under the total, e.g. the button recording a payout.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ManagementPanel(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatMoney(balance.total),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: balance.total < 0 ? ManagementColors.cancelled : null),
                    ),
                  ],
                ),
                if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond)),
                if (action != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(alignment: Alignment.centerLeft, child: action),
                  ),
              ],
            ),
          ),
          for (final line in balance.lines) DebtLineTile(line: line),
        ],
      ),
    );
  }
}

/// A payout: to or from whom ([title]), its day, its amount, and its cancellation.
class PayoutRow extends StatelessWidget {
  const PayoutRow({super.key, required this.payout, required this.title, this.onCancel});

  final GiftVoucherPayout payout;
  final String title;

  /// Cancels the payout, offered while it is not.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uses = payout.lines.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  'Virement du ${debtDay.format(payout.paidOn)} · $uses ligne${uses > 1 ? 's' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatMoney(payout.amount), style: theme.textTheme.bodyMedium?.copyWith(decoration: payout.isCancelled ? TextDecoration.lineThrough : null)),
              if (payout.isCancelled)
                Text(
                  'Annulé',
                  style: theme.textTheme.labelSmall?.copyWith(color: ManagementColors.cancelled, fontWeight: FontWeight.w700),
                )
              else if (onCancel != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: ManagementColors.cancelled,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: onCancel,
                  child: const Text('Annuler'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
