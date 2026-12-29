import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/management/gift_voucher_access_gate.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

final _voucherProvider = FutureProvider.autoDispose.family<ManagedGiftVoucher, int>((ref, id) async {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) throw const GiftVoucherException('Not signed in', statusCode: 401);
  return ref.watch(giftVouchersServiceProvider).voucher(id, token: token);
});

final _day = DateFormat('dd/MM/yyyy');

/// A gift voucher, with its uses, and its cancellation by its collector.
class ManagedGiftVoucherPage extends StatelessWidget {
  const ManagedGiftVoucherPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) => GiftVoucherAccessGate(title: 'Bon cadeau', builder: (context, _) => _VoucherDetail(id: id));
}

class _VoucherDetail extends ConsumerWidget {
  const _VoucherDetail({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voucher = ref.watch(_voucherProvider(id));
    final gutter = ManagementBreakpoints.gutter(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: voucher.value?.code ?? 'Bon cadeau',
            leading: IconButton(tooltip: 'Retour aux bons cadeaux', onPressed: () => context.go('/admin/bons-cadeaux'), icon: const Icon(LucideIcons.arrowLeft)),
          ),
          Expanded(
            child: voucher.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ManagementEmptyState(
                icon: LucideIcons.circleAlert,
                title: 'Impossible de charger ce bon cadeau',
                message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : null,
              ),
              data: (voucher) => SingleChildScrollView(
                padding: EdgeInsets.all(gutter),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Summary(voucher: voucher),
                        const SizedBox(height: 16),
                        _Uses(uses: voucher.uses),
                        if (voucher.status != 'cancelled') ...[
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: ManagementColors.cancelled),
                              onPressed: () => _cancel(context, ref, voucher),
                              icon: const Icon(LucideIcons.ban, size: 18),
                              label: const Text('Annuler le bon'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, ManagedGiftVoucher voucher) async {
    final cancelled = await showDialog<bool>(context: context, builder: (context) => _CancelDialog(voucher: voucher));
    if (cancelled != true || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bon annulé')));
    ref.invalidate(_voucherProvider(id));
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.voucher});

  final ManagedGiftVoucher voucher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond))),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );

    final offered = voucher.kind == 'offered';
    return ManagementPanel(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(giftVoucherKindLabel(voucher.kind), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
                  GiftVoucherStatusBadge(status: voucher.status),
                ],
              ),
              line('Solde', '${formatMoney(voucher.balance)} sur ${formatMoney(voucher.initialAmount)}'),
              line('Émis le', _day.format(voucher.issuedAt.toLocal())),
              line('Expire le', _day.format(voucher.expiresAt.toLocal())),
              if (!offered && voucher.buyerName != null) line('Acheteur', voucher.buyerName!),
              if (voucher.email != null) line(offered ? 'Destinataire' : 'Email', voucher.email!),
              if (voucher.beneficiaryName != null) line('Bénéficiaire', voucher.beneficiaryName!),
              if (voucher.message != null) line('Message', voucher.message!),
              if (voucher.internalReason != null) line('Motif interne', voucher.internalReason!),
              if (voucher.cancellationReason != null) line('Motif d\'annulation', voucher.cancellationReason!),
            ],
          ),
        ),
      ],
    );
  }
}

class _Uses extends StatelessWidget {
  const _Uses({required this.uses});

  final List<ManagedGiftVoucherUse> uses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('UTILISATIONS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        if (uses.isEmpty)
          Text('Ce bon n\'a pas encore été utilisé.', style: muted)
        else
          ManagementPanel(
            children: [
              for (final use in uses)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(use.rambleTitle, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              [if (use.rambleDate != null) _day.format(use.rambleDate!.toLocal()), use.guideName, 'réservation n° ${use.reservationId}'].join(' · '),
                              style: muted,
                            ),
                            if (use.recreditedAmount > 0) Text('${formatMoney(use.recreditedAmount)} recrédité sur ${formatMoney(use.amount)}', style: muted),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(formatMoney(use.netAmount), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Asks the reason of the cancellation, recalling that the uses stay due, then cancels the voucher.
class _CancelDialog extends ConsumerStatefulWidget {
  const _CancelDialog({required this.voucher});

  final ManagedGiftVoucher voucher;

  @override
  ConsumerState<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends ConsumerState<_CancelDialog> {
  final _reason = TextEditingController();
  String? _invalid;
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _invalid = 'Indiquez le motif de l\'annulation.');
      return;
    }
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _invalid = null;
      _error = null;
      _isSaving = true;
    });
    try {
      await ref.read(giftVouchersServiceProvider).cancel(widget.voucher.id, reason: reason, token: token);
      if (mounted) Navigator.of(context).pop(true);
    } on GiftVoucherException catch (e) {
      if (mounted) setState(() => _error = giftVoucherErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Annuler le bon ?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Le solde du bon ${widget.voucher.code} passe à 0 € et il ne peut plus être utilisé. Les utilisations déjà faites restent dues aux guides.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('cancel-reason'),
              controller: _reason,
              decoration: InputDecoration(labelText: 'Motif', errorText: _invalid),
            ),
            if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _isSaving ? null : () => Navigator.of(context).pop(false), child: const Text('Retour')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: ManagementColors.cancelled),
          onPressed: _isSaving ? null : _cancel,
          child: const Text('Annuler le bon'),
        ),
      ],
    );
  }
}
