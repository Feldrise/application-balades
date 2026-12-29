import 'package:balade/themes/lucide_icons.dart';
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
      loading: () => const Scaffold(backgroundColor: Colors.transparent, body: Center(child: CircularProgressIndicator())),
      error: (_, _) => _refused(),
      data: (access) => (offering ? access.offer : access.manage) ? builder(context, access) : _refused(),
    );
  }

  Widget _refused() => Scaffold(
    backgroundColor: Colors.transparent,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManagementPageHeader(title: title),
        const ManagementEmptyState(
          icon: LucideIcons.lock,
          title: 'Accès réservé',
          message: 'Les bons cadeaux sont réservés au guide encaisseur et aux administrateurs qui gèrent les paiements.',
        ),
      ],
    ),
  );
}

/// The badge of the status of a voucher: « Actif », « Expiré », « Épuisé » or « Annulé ».
class GiftVoucherStatusBadge extends StatelessWidget {
  const GiftVoucherStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'active' => ManagementColors.confirmed,
      'cancelled' => ManagementColors.cancelled,
      _ => ManagementColors.draft,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(giftVoucherStatusLabel(status), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}
