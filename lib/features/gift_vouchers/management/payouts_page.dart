import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/management/gift_voucher_access_gate.dart';
import 'package:balade/features/gift_vouchers/widgets/debt_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

String _token(Ref ref) {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) throw const GiftVoucherException('Not signed in', statusCode: 401);
  return token;
}

/// What the collectors the account sees owe the guides.
final giftVoucherDebtsProvider = FutureProvider.autoDispose<GiftVoucherDebts>((ref) => ref.watch(giftVouchersServiceProvider).debts(token: _token(ref)));

/// The payouts of the collectors the account sees, latest first.
final giftVoucherPayoutsProvider = FutureProvider.autoDispose<List<GiftVoucherPayout>>((ref) => ref.watch(giftVouchersServiceProvider).payouts(token: _token(ref)));

/// What the collector owes each guide, apart what offered vouchers paid them, and his payouts.
class PayoutsPage extends StatelessWidget {
  const PayoutsPage({super.key});

  @override
  Widget build(BuildContext context) => GiftVoucherAccessGate(title: 'Reversements', builder: (context, _) => const _Payouts());
}

class _Payouts extends ConsumerWidget {
  const _Payouts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gutter = ManagementBreakpoints.gutter(context);
    final debts = ref.watch(giftVoucherDebtsProvider);
    final payouts = ref.watch(giftVoucherPayoutsProvider);
    const loading = Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
    Widget failed(Object e) =>
        ManagementEmptyState(icon: LucideIcons.circleAlert, title: 'Impossible de charger les reversements', message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : null);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: 'Reversements',
            leading: IconButton(tooltip: 'Retour aux bons cadeaux', onPressed: () => context.go('/admin/bons-cadeaux'), icon: const Icon(LucideIcons.arrowLeft)),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, gutter),
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...debts.when(
                          loading: () => [loading],
                          error: (e, _) => [failed(e)],
                          data: (debts) => _debts(context, debts),
                        ),
                        const DebtSectionLabel('HISTORIQUE DES REVERSEMENTS'),
                        payouts.when(
                          loading: () => loading,
                          error: (e, _) => failed(e),
                          data: (payouts) => payouts.isEmpty
                              ? const Text('Aucun reversement enregistré.')
                              : ManagementPanel(
                                  children: [
                                    for (final payout in payouts)
                                      PayoutRow(payout: payout, title: payout.guideName, onCancel: () => _cancel(context, ref, payout)),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _debts(BuildContext context, GiftVoucherDebts debts) {
    // An admin sees the debts of every collector: each one is then told.
    final severalCollectors = {for (final debt in [...debts.debts, ...debts.offered]) debt.collectorGuideId}.length > 1;
    return [
      const DebtSectionLabel('À REVERSER'),
      if (debts.debts.isEmpty)
        const ManagementEmptyState(icon: LucideIcons.circleCheck, title: 'Rien à reverser', message: 'Aucune utilisation de bon cadeau acheté n\'est due aux autres guides.')
      else
        for (final debt in debts.debts)
          GuideBalancePanel(
            title: debt.guideName,
            subtitle: severalCollectors ? 'Dû par ${debt.collectorName}' : null,
            balance: debt,
            action: OutlinedButton.icon(
              key: Key('pay-out-${debt.collectorGuideId}-${debt.guideId}'),
              onPressed: () => context.go('/admin/bons-cadeaux/reversements/nouveau?collecteur=${debt.collectorGuideId}&guide=${debt.guideId}'),
              icon: const Icon(LucideIcons.banknote, size: 18),
              label: const Text('Enregistrer un reversement'),
            ),
          ),
      if (debts.offered.isNotEmpty) ...[
        const DebtSectionLabel('BONS OFFERTS CHEZ D\'AUTRES GUIDES', note: 'Hors total : les bons offerts ne donnent lieu à aucun reversement, ils s\'arrangent directement avec les guides.'),
        for (final offered in debts.offered)
          GuideBalancePanel(title: offered.guideName, subtitle: severalCollectors ? 'Offert par ${offered.collectorName}' : null, balance: offered),
      ],
    ];
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, GiftVoucherPayout payout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler ce reversement ?'),
        content: Text('Les lignes qu\'il a soldées redeviendront dues à ${payout.guideName}. À faire seulement pour un reversement saisi par erreur.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Retour')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ManagementColors.cancelled),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Annuler le reversement'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(giftVouchersServiceProvider).cancelPayout(payout.id, token: token);
      messenger.showSnackBar(const SnackBar(content: Text('Reversement annulé')));
    } on GiftVoucherException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(giftVoucherErrorMessage(e))));
    }
    ref.invalidate(giftVoucherDebtsProvider);
    ref.invalidate(giftVoucherPayoutsProvider);
  }
}
