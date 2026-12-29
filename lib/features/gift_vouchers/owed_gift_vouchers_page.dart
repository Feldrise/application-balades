import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/debt_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _owedProvider = FutureProvider.autoDispose<GiftVoucherOwed>((ref) async {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) throw const GiftVoucherException('Not signed in', statusCode: 401);
  return ref.watch(giftVouchersServiceProvider).owed(token: token);
});

/// What the guide is owed for the gift vouchers used on his balades, what was paid out to him, and apart what offered
/// vouchers paid him.
class OwedGiftVouchersPage extends ConsumerWidget {
  const OwedGiftVouchersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owed = ref.watch(_owedProvider);
    final gutter = ManagementBreakpoints.gutter(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: 'Ce qui m\'est dû',
            subtitle: 'Bons cadeaux',
            leading: IconButton(tooltip: 'Retour à mon profil', onPressed: () => context.go('/admin/mon-profil'), icon: const Icon(LucideIcons.arrowLeft)),
          ),
          Expanded(
            child: owed.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ManagementEmptyState(
                icon: LucideIcons.circleAlert,
                title: 'Impossible de charger ce qui vous est dû',
                message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : null,
              ),
              data: (owed) => ListView(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, gutter),
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const DebtSectionLabel(
                            'À RECEVOIR',
                            note: 'Les bons cadeaux achetés et utilisés sur vos balades, que le guide encaisseur vous reverse.',
                          ),
                          if (owed.due.isEmpty)
                            const Text('Rien ne vous est dû pour le moment.')
                          else
                            for (final due in owed.due) GuideBalancePanel(title: 'Dû par ${due.collectorName}', balance: due),
                          const DebtSectionLabel('REVERSEMENTS REÇUS'),
                          if (owed.payouts.isEmpty)
                            const Text('Aucun reversement reçu.')
                          else
                            ManagementPanel(
                              children: [for (final payout in owed.payouts) PayoutRow(payout: payout, title: 'De ${payout.collectorName}')],
                            ),
                          const DebtSectionLabel(
                            'PAYÉ PAR BONS OFFERTS',
                            note: 'Hors reversements : les bons offerts par le guide encaisseur s\'arrangent directement avec lui.',
                          ),
                          if (owed.offered.isEmpty)
                            const Text('Aucune balade payée par un bon offert.')
                          else
                            for (final offered in owed.offered) GuideBalancePanel(title: 'Offerts par ${offered.collectorName}', balance: offered),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
