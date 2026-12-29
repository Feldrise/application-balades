import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final debtDay = DateFormat('dd/MM/yyyy');

/// The title of a section of the gift voucher debts, e.g. « Reversements reçus ».
class DebtSectionLabel extends StatelessWidget {
  const DebtSectionLabel(this.label, {super.key, this.note});

  final String label;

  /// Told under the label, e.g. that the section is left out of the total.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace16, bottom: Valeurs.espace8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(label, style: text.titleMedium?.copyWith(fontSize: Valeurs.texte17)),
          ),
          if (note != null) Text(note!, style: text.labelSmall),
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
].join(', ');

/// The red of what is taken back.
Color? _negative(int amount) => amount < 0 ? Valeurs.couleurErreur : null;

/// A line of what is owed: its balade, what it is, and its amount, negative for an adjustment.
class DebtLineTile extends StatelessWidget {
  const DebtLineTile({super.key, required this.line});

  final GiftVoucherDebtLine line;

  @override
  Widget build(BuildContext context) {
    return ManagementRow(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.rambleTitle, style: TableText.cell(context)),
                Text(debtLineDetail(line), style: TableText.detail(context)),
              ],
            ),
          ),
          const SizedBox(width: Valeurs.espace8),
          Text(formatMoney(line.amount), style: TableText.cell(context)?.copyWith(color: _negative(line.amount))),
        ],
      ),
    );
  }
}

/// What a collector owes a guide, or what offered vouchers paid them: [title], the total and the lines.
class GuideBalancePanel extends StatelessWidget {
  const GuideBalancePanel({super.key, required this.title, required this.balance, this.subtitle, this.action, this.waits = false});

  final String title;
  final String? subtitle;
  final GiftVoucherGuideBalance balance;

  /// Under the total, e.g. the button recording a payout.
  final Widget? action;

  /// Whether the total waits to be paid out: « À reverser », in yellow.
  final bool waits;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Valeurs.espace12),
      child: ManagementTable(
        rows: [
          ManagementRow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: TableText.name(context))),
                    const SizedBox(width: Valeurs.espace8),
                    Text(formatMoney(balance.total), style: TableText.name(context)?.copyWith(color: _negative(balance.total))),
                  ],
                ),
                if (subtitle != null) Text(subtitle!, style: TableText.detail(context)),
                if (waits || action != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Valeurs.espace8),
                    child: Wrap(
                      spacing: Valeurs.espace12,
                      runSpacing: Valeurs.espace8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (waits) const StatusText('À reverser', tone: StatusTone.yours, dense: true),
                        ?action,
                      ],
                    ),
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
    final uses = payout.lines.length;
    return ManagementRow(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TableText.name(context)),
                Text('Virement du ${debtDay.format(payout.paidOn)}, $uses ligne${uses > 1 ? 's' : ''}', style: TableText.detail(context)),
              ],
            ),
          ),
          const SizedBox(width: Valeurs.espace8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatMoney(payout.amount), style: TableText.cell(context)?.copyWith(decoration: payout.isCancelled ? TextDecoration.lineThrough : null)),
              if (payout.isCancelled)
                const StatusText('Annulé', tone: StatusTone.over, dense: true)
              else if (onCancel != null)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Valeurs.couleurErreur, padding: EdgeInsets.zero),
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
