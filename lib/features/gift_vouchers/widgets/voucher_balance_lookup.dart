import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/gift_vouchers/widgets/voucher_status.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The lookup of a gift voucher from its code, without account: the code field and « Voir le solde », then the
/// balance. On the balance page and at the bottom of the gift voucher page.
class VoucherBalanceLookup extends ConsumerStatefulWidget {
  const VoucherBalanceLookup({super.key});

  @override
  ConsumerState<VoucherBalanceLookup> createState() => _VoucherBalanceLookupState();
}

class _VoucherBalanceLookupState extends ConsumerState<VoucherBalanceLookup> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  bool _isLoading = false;
  GiftVoucherBalance? _voucher;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _lookUp() async {
    if (!validateOrFocus(_formKey)) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _voucher = null;
    });
    try {
      // Sent as typed: the API ignores case, spaces and dashes.
      final voucher = await ref.read(giftVouchersServiceProvider).lookup(_code.text);
      if (mounted) setState(() => _voucher = voucher);
    } on GiftVoucherException catch (e) {
      if (mounted) setState(() => _error = giftVoucherErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucher = _voucher;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelledField(
            label: 'Code du bon',
            controller: _code,
            hint: 'XXXX-XXXX-XXXX-XXXX',
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez le code inscrit sur le bon' : null,
            onSubmitted: (_) => _lookUp(),
          ),
          const SizedBox(height: Valeurs.espace12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(onPressed: _isLoading ? null : _lookUp, child: Text(_isLoading ? 'Recherche en cours…' : 'Voir le solde')),
          ),
          if (_error != null) ...[const SizedBox(height: Valeurs.espace16), Message(_error!, kind: MessageKind.error)],
          if (voucher != null) ...[const SizedBox(height: Valeurs.espace24), VoucherBalanceCard(voucher: voucher)],
        ],
      ),
    );
  }
}

/// The balance of a voucher: its status in words, the balance in ink (and in the oval while it can be used), « sur N €
/// au départ », the code and the end of validity; « Choisir une balade » when it can be used.
class VoucherBalanceCard extends StatelessWidget {
  const VoucherBalanceCard({super.key, required this.voucher});

  final GiftVoucherBalance voucher;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final expiry = DateFormat('d MMMM y', 'fr').format(voucher.expiresAt.toLocal());
    final active = voucher.status == 'active';
    final explanation = switch (voucher.status) {
      'expired' => 'Ce bon a expiré : il ne peut plus être utilisé.',
      'exhausted' => 'Ce bon a été entièrement utilisé.',
      'cancelled' => 'Ce bon a été annulé : il ne peut plus être utilisé.',
      _ => 'Utilisable sur toutes les balades avec paiement en ligne. Saisissez le code au moment de payer une réservation confirmée.',
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Valeurs.espace24,
            runSpacing: Valeurs.espace16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (active) PriceOval(amount: voucher.balance / 100),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusText(giftVoucherStatusLabel(voucher.status), tone: giftVoucherStatusTone(voucher.status)),
                  Text('Solde ${euros(voucher.balance / 100)}', style: text.headlineMedium),
                  Text('sur ${euros(voucher.initialAmount / 100)} au départ', style: text.bodyLarge),
                  Text(voucher.status == 'expired' ? 'Expiré le $expiry' : 'Valable jusqu\'au $expiry', style: text.bodyLarge),
                ],
              ),
            ],
          ),
          const SizedBox(height: Valeurs.espace16),
          CleanBreaks(child: Text(voucher.code, style: text.titleMedium)),
          Text(explanation, style: text.bodySmall),
          if (active) ...[
            const SizedBox(height: Valeurs.espace16),
            OutlinedButton(onPressed: () => context.go('/balades'), child: const Text('Choisir une balade')),
          ],
        ],
      ),
    );
  }
}

/// « Consultez son solde », at the bottom of the gift voucher page, for who received one.
class GiftBalanceBlock extends StatelessWidget {
  const GiftBalanceBlock({super.key});

  @override
  Widget build(BuildContext context) => PublicBlock(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Consultez son solde'),
        const SizedBox(height: Valeurs.espace8),
        Text(
          'Le code est inscrit sur le bon. Le solde se garde d\'une balade à l\'autre, jusqu\'à la fin de validité.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: Valeurs.espace16),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: const VoucherBalanceLookup()),
      ],
    ),
  );
}
