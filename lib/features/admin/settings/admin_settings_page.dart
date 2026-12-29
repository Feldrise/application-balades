import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/guides/guides_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The settings of the platform, for the admins: the collector of the gift vouchers.
class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ManagementPageHeader(title: 'Paramètres'),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(ManagementBreakpoints.gutter(context)),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: const _GiftVoucherCollectorSetting()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The guides who may collect, and the one designated.
typedef _CollectorChoice = ({List<Guide> guides, int? collectorId});

final _collectorChoiceProvider = FutureProvider.autoDispose<_CollectorChoice>((ref) async {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) throw const GiftVoucherException('Not signed in', statusCode: 401);
  final guides = await GuidesService.instance.fetchGuides('', authorization: token);
  final collectorId = await ref.read(giftVouchersServiceProvider).collector(token: token);
  return (guides: guides, collectorId: collectorId);
});

/// Designates the guide who collects the sales of gift vouchers, among the guides with online payment.
class _GiftVoucherCollectorSetting extends ConsumerStatefulWidget {
  const _GiftVoucherCollectorSetting();

  @override
  ConsumerState<_GiftVoucherCollectorSetting> createState() => _GiftVoucherCollectorSettingState();
}

class _GiftVoucherCollectorSettingState extends ConsumerState<_GiftVoucherCollectorSetting> {
  /// The guide chosen, once changed: null until the admin changes it.
  int? _chosen;
  bool _changed = false;
  bool _isSaving = false;
  String? _error;

  Future<void> _save() async {
    final token = ref.read(authenticationProvider)?.token;
    if (token == null) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref.read(giftVouchersServiceProvider).setCollector(_chosen, token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guide encaisseur enregistré')));
    } on GiftVoucherException catch (e) {
      if (mounted) setState(() => _error = giftVoucherErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choice = ref.watch(_collectorChoiceProvider);

    return ManagementPanel(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Guide encaisseur des bons cadeaux', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Il encaisse sur son compte Stripe la vente de tous les bons cadeaux, puis reverse aux autres guides ce qui est utilisé sur leurs balades. '
                'Seuls les guides avec le paiement en ligne peuvent l\'être. Les bons déjà vendus restent à l\'encaisseur qui les a encaissés.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              choice.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => ReservationNotice(
                  icon: LucideIcons.circleAlert,
                  color: theme.colorScheme.error,
                  message: e is GiftVoucherException ? giftVoucherErrorMessage(e) : 'Impossible de charger les guides. Réessayez dans un instant.',
                ),
                data: (choice) => _buildChoice(choice),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChoice(_CollectorChoice choice) {
    final selected = _changed ? _chosen : choice.collectorId;
    final paying = [
      for (final g in choice.guides)
        if (g.paymentEnabled || g.id == choice.collectorId) g,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int?>(
          key: const Key('gift-voucher-collector'),
          initialValue: selected,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Guide encaisseur'),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('Aucun guide encaisseur')),
            for (final guide in paying)
              DropdownMenuItem<int?>(
                value: guide.id,
                child: Text('${guide.firstName} ${guide.lastName}', overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() {
            _chosen = id;
            _changed = true;
          }),
        ),
        if (selected == null) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Sans guide encaisseur, les bons cadeaux ne peuvent pas être achetés.')),
        if (_error != null) ...[const SizedBox(height: 12), ReservationNotice(icon: LucideIcons.circleAlert, color: Theme.of(context).colorScheme.error, message: _error!)],
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _isSaving || !_changed ? null : _save,
            child: _isSaving ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Enregistrer'),
          ),
        ),
      ],
    );
  }
}
