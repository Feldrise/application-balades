import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/features/navigation/public/choice_button.dart';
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

const _statuses = {null: 'Tous les statuts', 'active': 'Valables', 'expired': 'Expirés', 'exhausted': 'Épuisés', 'cancelled': 'Annulés'};
const _kinds = {null: 'Tous les types', 'purchased': 'Achetés', 'offered': 'Offerts'};

/// The gift vouchers of the collector, found by code or email, status and kind, and the way to offer one.
class ManagedGiftVouchersPage extends StatelessWidget {
  const ManagedGiftVouchersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GiftVoucherAccessGate(
      title: 'Bons cadeaux',
      builder: (context, access) => _VoucherList(canOffer: access.offer),
    );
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
    final vouchers = ref.watch(_vouchersProvider(_query));

    return ManagementScrollPage(
      header: ManagementPageHeader(
        title: 'Bons cadeaux',
        actions: [
          if (widget.canOffer)
            FilledButton.icon(
              onPressed: () => context.go('/admin/bons-cadeaux/offrir'),
              icon: const Icon(LucideIcons.gift),
              label: const Text('Offrir un bon'),
            ),
        ],
        below: ManagementSearchField(key: const Key('gift-voucher-search'), label: 'Rechercher un code ou un e-mail', onChanged: _search),
      ),
      children: [
        Wrap(
          spacing: Valeurs.espace8,
          runSpacing: Valeurs.espace8,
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
        const SizedBox(height: Valeurs.espace16),
        ManagementPanel(
          children: [
            ManagementLinkTile(
              icon: LucideIcons.banknote,
              title: 'Reversements',
              detail: 'Ce que vous devez aux guides et vos virements',
              onTap: () => context.go('/admin/bons-cadeaux/reversements'),
            ),
          ],
        ),
        const SizedBox(height: Valeurs.espace16),
        vouchers.when(
          loading: () => const ManagementLoading(),
          error: (e, _) => giftVoucherLoadError('Impossible de charger les bons cadeaux', e, () => ref.invalidate(_vouchersProvider(_query))),
          data: (vouchers) => vouchers.isEmpty
              ? const ManagementPanel(
                  children: [ManagementEmptyState(title: 'Aucun bon cadeau', message: 'Aucun bon ne correspond à cette recherche.')],
                )
              : ManagementTable(
                  caption: '${vouchers.length} ${vouchers.length > 1 ? 'bons' : 'bon'}',
                  rows: [for (final voucher in vouchers) _VoucherRow(voucher: voucher)],
                ),
        ),
      ],
    );
  }
}

/// A choice among [labels], opened in a menu; the first one, without a value, filters nothing.
class _Filter extends StatelessWidget {
  const _Filter({super.key, required this.value, required this.labels, required this.onChanged});

  final String? value;
  final Map<String?, String> labels;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [for (final entry in labels.entries) MenuItemButton(onPressed: () => onChanged(entry.key), child: Text(entry.value))],
    builder: (context, controller, _) => ChoiceButton(
      label: labels[value]!,
      background: Valeurs.couleurSurface,
      selected: value != null,
      trailing: LucideIcons.chevronDown,
      onTap: () => controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}

class _VoucherRow extends StatelessWidget {
  const _VoucherRow({required this.voucher});

  final ManagedGiftVoucher voucher;

  @override
  Widget build(BuildContext context) {
    final detail = TableText.detail(context);
    return ManagementRow(
      onTap: () => context.go('/admin/bons-cadeaux/${voucher.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CleanBreaks(child: Text(voucher.code, style: TableText.name(context))),
              ),
              const SizedBox(width: Valeurs.espace8),
              GiftVoucherStatusBadge(status: voucher.status, dense: true),
            ],
          ),
          CleanBreaks(child: Text([giftVoucherKindLabel(voucher.kind), ?voucher.email].join(', '), style: detail)),
          Text(
            '${formatMoney(voucher.balance)} sur ${formatMoney(voucher.initialAmount)}, expire le ${DateFormat('dd/MM/yyyy').format(voucher.expiresAt.toLocal())}',
            style: detail,
          ),
        ],
      ),
    );
  }
}
