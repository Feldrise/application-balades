import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/management/gift_voucher_access_gate.dart';
import 'package:balade/features/gift_vouchers/management/payouts_page.dart';
import 'package:balade/features/gift_vouchers/widgets/debt_widgets.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The payout of the collector [collectorId] to the guide [guideId]: its day and the lines it settles, every one
/// checked at first.
class NewPayoutPage extends StatelessWidget {
  const NewPayoutPage({super.key, required this.collectorId, required this.guideId});

  final int collectorId;
  final int guideId;

  @override
  Widget build(BuildContext context) => GiftVoucherAccessGate(title: 'Reversement', builder: (context, _) => _NewPayout(collectorId: collectorId, guideId: guideId));
}

class _NewPayout extends ConsumerWidget {
  const _NewPayout({required this.collectorId, required this.guideId});

  final int collectorId;
  final int guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(giftVoucherDebtsProvider);
    final balance = debts.value?.debts.where((d) => d.collectorGuideId == collectorId && d.guideId == guideId).firstOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: balance == null ? 'Reversement' : 'Reversement à ${balance.guideName}',
            leading: IconButton(tooltip: 'Retour aux reversements', onPressed: () => context.go('/admin/bons-cadeaux/reversements'), icon: const Icon(LucideIcons.arrowLeft)),
          ),
          Expanded(
            child: debts.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ManagementEmptyState(
                icon: LucideIcons.circleAlert,
                title: 'Impossible de charger ce qui est dû',
                message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : null,
              ),
              data: (_) => balance == null
                  ? const ManagementEmptyState(icon: LucideIcons.circleCheck, title: 'Rien à reverser', message: 'Rien n\'est dû à ce guide.')
                  : _PayoutForm(balance: balance),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayoutForm extends ConsumerStatefulWidget {
  const _PayoutForm({required this.balance});

  final GiftVoucherGuideBalance balance;

  @override
  ConsumerState<_PayoutForm> createState() => _PayoutFormState();
}

class _PayoutFormState extends ConsumerState<_PayoutForm> {
  /// The lines left unchecked, by kind and id.
  final _unchecked = <(String, int)>{};
  DateTime _paidOn = DateUtils.dateOnly(clock.now());
  bool _saving = false;
  String? _error;

  bool _checked(GiftVoucherDebtLine line) => !_unchecked.contains((line.kind, line.id));

  int get _amount => widget.balance.lines.where(_checked).fold(0, (total, line) => total + line.amount);

  Future<void> _pickDay() async {
    final day = await showDatePicker(context: context, initialDate: _paidOn, firstDate: DateTime(2020), lastDate: DateUtils.dateOnly(clock.now()).add(const Duration(days: 365)));
    if (day != null) setState(() => _paidOn = day);
  }

  Future<void> _save() async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    final checked = widget.balance.lines.where(_checked);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final payout = await ref
          .read(giftVouchersServiceProvider)
          .payOut(
            token: token,
            collectorGuideId: widget.balance.collectorGuideId,
            guideId: widget.balance.guideId,
            paidOn: _paidOn,
            useIds: [for (final line in checked) if (!line.isAdjustment) line.id],
            adjustmentIds: [for (final line in checked) if (line.isAdjustment) line.id],
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reversement de ${formatMoney(payout.amount)} enregistré')));
      ref.invalidate(giftVoucherDebtsProvider);
      ref.invalidate(giftVoucherPayoutsProvider);
      context.go('/admin/bons-cadeaux/reversements');
    } on GiftVoucherException catch (e) {
      if (mounted) setState(() => _error = giftVoucherErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gutter = ManagementBreakpoints.gutter(context);
    final amount = _amount;

    return ListView(
      padding: EdgeInsets.all(gutter),
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Enregistrez le virement fait à ${widget.balance.guideName} et les lignes qu\'il solde.', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                ManagementPanel(
                  children: [
                    ListTile(
                      key: const Key('payout-day'),
                      title: const Text('Date du virement'),
                      subtitle: Text(debtDay.format(_paidOn)),
                      trailing: const Icon(LucideIcons.calendarDays),
                      onTap: _pickDay,
                    ),
                  ],
                ),
                const DebtSectionLabel('LIGNES SOLDÉES'),
                ManagementPanel(
                  children: [
                    for (final line in widget.balance.lines)
                      CheckboxListTile(
                        value: _checked(line),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(line.rambleTitle),
                        subtitle: Text('${formatMoney(line.amount)} · ${debtLineDetail(line)}'),
                        onChanged: (checked) => setState(() => checked == true ? _unchecked.remove((line.kind, line.id)) : _unchecked.add((line.kind, line.id))),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Montant du reversement : ${formatMoney(amount)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (amount <= 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Le montant d\'un reversement doit être positif : les recrédits après reversement se déduisent du prochain.',
                      style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond),
                    ),
                  ),
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(onPressed: amount <= 0 || _saving ? null : _save, child: const Text('Enregistrer le reversement')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
