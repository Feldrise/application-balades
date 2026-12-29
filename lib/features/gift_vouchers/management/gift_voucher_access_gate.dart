import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows [builder] to whoever manages gift vouchers ([offering]: offers them), and tells the others the pages are not
/// theirs.
class GiftVoucherAccessGate extends ConsumerWidget {
  const GiftVoucherAccessGate({super.key, required this.title, required this.builder, this.offering = false});

  /// The title of the page, kept when access is refused.
  final String title;
  final bool offering;
  final Widget Function(BuildContext context, GiftVoucherAccess access) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(giftVoucherAccessProvider);
    return access.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _refused(),
      data: (access) => (offering ? access.offer : access.manage) ? builder(context, access) : _refused(),
    );
  }

  Widget _refused() => ManagementScrollPage(
    header: ManagementPageHeader(title: title),
    maxWidth: managementReadingWidth,
    children: const [
      ManagementPanel(
        children: [
          ManagementEmptyState(
            title: 'Accès réservé',
            message: 'Les bons cadeaux sont réservés au guide encaisseur et aux administrateurs qui gèrent les paiements.',
          ),
        ],
      ),
    ],
  );
}

/// The status of a voucher, in a word: « Valable », « Expiré », « Épuisé » or « Annulé ».
class GiftVoucherStatusBadge extends StatelessWidget {
  const GiftVoucherStatusBadge({super.key, required this.status, this.dense = false});

  final String status;

  /// At the size of a table.
  final bool dense;

  @override
  Widget build(BuildContext context) => StatusText(
    giftVoucherStatusLabel(status),
    tone: switch (status) {
      'cancelled' || 'expired' => StatusTone.over,
      'exhausted' => StatusTone.plain,
      _ => StatusTone.good,
    },
    dense: dense,
  );
}

/// Why the gift vouchers could not be loaded, and « Réessayer ».
Widget giftVoucherLoadError(String title, Object error, VoidCallback retry) => ManagementLoadError(
  title: title,
  message: error is GiftVoucherException ? giftVoucherErrorMessage(error) : 'Vérifiez votre connexion puis réessayez.',
  retry: retry,
);
