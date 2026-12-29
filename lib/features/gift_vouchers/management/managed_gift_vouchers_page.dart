import 'package:balade/themes/lucide_icons.dart';
import 'dart:async';
import 'package:balade/themes/valeurs.dart';

import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/management/gift_voucher_access_gate.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// What the collector looks for among the vouchers.
typedef GiftVoucherQuery = ({String search, String? status, String? kind});

final _vouchersProvider = FutureProvider.autoDispose.family<List<ManagedGiftVoucher>, GiftVoucherQuery>((ref, query) async {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) throw const GiftVoucherException('Not signed in', statusCode: 401);
  return ref.watch(giftVouchersServiceProvider).list(token: token, search: query.search, status: query.status, kind: query.kind);
});

const _statuses = {null: 'Tous les statuts', 'active': 'Actifs', 'expired': 'Expirés', 'exhausted': 'Épuisés', 'cancelled': 'Annulés'};
const _kinds = {null: 'Tous les types', 'purchased': 'Achetés', 'offered': 'Offerts'};

/// The gift vouchers of the collector, found by code or email, status and kind, and the way to offer one.
class ManagedGiftVouchersPage extends StatelessWidget {
  const ManagedGiftVouchersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GiftVoucherAccessGate(title: 'Bons cadeaux', builder: (context, access) => _VoucherList(canOffer: access.offer));
  }
}

class _VoucherList extends ConsumerStatefulWidget {
  const _VoucherList({required this.canOffer});

  final bool canOffer;

  @override
  ConsumerState<_VoucherList> createState() => _VoucherListState();
}

class _VoucherListState extends ConsumerState<_VoucherList> {
  GiftVoucherQuery _query = (search: '', status: null, kind: null);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = (search: text, status: _query.status, kind: _query.kind));
    });
  }

  @override
  Widget build(BuildContext context) {
    final gutter = ManagementBreakpoints.gutter(context);
    final vouchers = ref.watch(_vouchersProvider(_query));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ManagementPageHeader(
            title: 'Bons cadeaux',
            actions: [if (widget.canOffer) ManagementHeaderButton(label: 'Offrir un bon', icon: LucideIcons.gift, onPressed: () => context.go('/admin/bons-cadeaux/offrir'))],
            bottom: KeyedSubtree(
              key: const Key('gift-voucher-search'),
              child: ManagementHeaderSearchField(hint: 'Code ou email', onChanged: _search),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(gutter),
              children: [
                ManagementPanel(
                  children: [
                    ListTile(
                      leading: const Icon(LucideIcons.banknote, color: Valeurs.couleurVert),
                      title: const Text('Reversements'),
                      subtitle: const Text('Ce que vous devez aux guides et vos virements'),
                      trailing: const Icon(LucideIcons.chevronRight),
                      onTap: () => context.go('/admin/bons-cadeaux/reversements'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _Filter(
                      key: const Key('gift-voucher-status'),
                      value: _query.status,
                      labels: _statuses,
                      onChanged: (status) => setState(() => _query = (search: _query.search, status: status, kind: _query.kind)),
                    ),
                    _Filter(
                      key: const Key('gift-voucher-kind'),
                      value: _query.kind,
                      labels: _kinds,
                      onChanged: (kind) => setState(() => _query = (search: _query.search, status: _query.status, kind: kind)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                vouchers.when(
                  loading: () => const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
                  error: (e, _) => ManagementEmptyState(
                    icon: LucideIcons.circleAlert,
                    title: 'Impossible de charger les bons cadeaux',
                    message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : null,
                  ),
                  data: (vouchers) => vouchers.isEmpty
                      ? const ManagementEmptyState(icon: LucideIcons.gift, title: 'Aucun bon cadeau', message: 'Aucun bon ne correspond à cette recherche.')
                      : ManagementPanel(children: [for (final voucher in vouchers) _VoucherRow(voucher: voucher)]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({super.key, required this.value, required this.labels, required this.onChanged});

  final String? value;
  final Map<String?, String> labels;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String?>(
      value: value,
      underline: const SizedBox.shrink(),
      borderRadius: BorderRadius.circular(8),
      items: [for (final entry in labels.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value))],
      onChanged: onChanged,
    );
  }
}

class _VoucherRow extends StatelessWidget {
  const _VoucherRow({required this.voucher});

  final ManagedGiftVoucher voucher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: Valeurs.couleurTexteSecond);
    return InkWell(
      onTap: () => context.go('/admin/bons-cadeaux/${voucher.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(voucher.code, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontFamily: 'monospace'), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                GiftVoucherStatusBadge(status: voucher.status),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                Text(giftVoucherKindLabel(voucher.kind), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                if (voucher.email != null) Text(voucher.email!, style: muted),
              ],
            ),
            Text('${formatMoney(voucher.balance)} sur ${formatMoney(voucher.initialAmount)} · expire le ${DateFormat('dd/MM/yyyy').format(voucher.expiresAt.toLocal())}', style: muted),
          ],
        ),
      ),
    );
  }
}
