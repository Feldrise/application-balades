import 'package:balade/features/navigation/public/text_links.dart';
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
final giftVoucherPayoutsProvider = FutureProvider.autoDispose<List<GiftVoucherPayout>>(
  (ref) => ref.watch(giftVouchersServiceProvider).payouts(token: _token(ref)),
);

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
    final debts = ref.watch(giftVoucherDebtsProvider);
    final payouts = ref.watch(giftVoucherPayoutsProvider);
    Widget failed(Object e, VoidCallback retry) => giftVoucherLoadError('Impossible de charger les reversements', e, retry);

    return ManagementScrollPage(
      header: ManagementPageHeader(
        title: 'Reversements',
        back: BackLink(label: 'Bons cadeaux', onTap: () => context.go('/admin/bons-cadeaux')),
      ),
      maxWidth: managementReadingWidth,
      children: [
        ...debts.when(
          loading: () => const [ManagementLoading()],
          error: (e, _) => [failed(e, () => ref.invalidate(giftVoucherDebtsProvider))],
          data: (debts) => _debts(context, debts),
        ),
        const DebtSectionLabel('Historique des reversements'),
        payouts.when(
          loading: () => const ManagementLoading(),
          error: (e, _) => failed(e, () => ref.invalidate(giftVoucherPayoutsProvider)),
          data: (payouts) => payouts.isEmpty
              ? const Text('Aucun reversement enregistré.')
              : ManagementTable(
                  rows: [for (final payout in payouts) PayoutRow(payout: payout, title: payout.guideName, onCancel: () => _cancel(context, ref, payout))],
                ),
        ),
      ],
    );
  }

  List<Widget> _debts(BuildContext context, GiftVoucherDebts debts) {
    // An admin sees the debts of every collector: each one is then told.
    final severalCollectors =
        {
          for (final debt in [...debts.debts, ...debts.offered]) debt.collectorGuideId,
        }.length >
        1;
    return [
      if (debts.debts.isEmpty)
        const ManagementPanel(
          children: [ManagementEmptyState(title: 'Rien à reverser', message: 'Aucune utilisation de bon cadeau acheté n\'est due aux autres guides.')],
        )
      else ...[
        const DebtSectionLabel('Ce qui est dû aux guides'),
        for (final debt in debts.debts)
          GuideBalancePanel(
            title: debt.guideName,
            subtitle: severalCollectors ? 'Dû par ${debt.collectorName}' : null,
            balance: debt,
            waits: debt.total > 0,
            action: OutlinedButton(
              key: Key('pay-out-${debt.collectorGuideId}-${debt.guideId}'),
              onPressed: () => context.go('/admin/bons-cadeaux/reversements/nouveau?collecteur=${debt.collectorGuideId}&guide=${debt.guideId}'),
              child: const Text('Enregistrer un reversement'),
            ),
          ),
      ],
      if (debts.offered.isNotEmpty) ...[
        const DebtSectionLabel(
          'Bons offerts chez d\'autres guides',
          note: 'Hors total : les bons offerts ne donnent lieu à aucun reversement, ils s\'arrangent directement avec les guides.',
        ),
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
          FilledButton(style: dangerButtonStyle, onPressed: () => Navigator.of(context).pop(true), child: const Text('Annuler le reversement')),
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
