import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/reservations/widgets/reservation_notices.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The lookup of a gift voucher from its code, without account: the code field and « Voir le solde », then the
/// balance in a card. On the balance page and at the bottom of the gift voucher page.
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
    if (!_formKey.currentState!.validate()) return;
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
    final field = TextFormField(
      controller: _code,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      decoration: const InputDecoration(labelText: 'Code du bon', hintText: 'XXXX-XXXX-XXXX-XXXX'),
      validator: (value) => (value?.trim().isEmpty ?? true) ? 'Indiquez le code inscrit sur le bon' : null,
      onFieldSubmitted: (_) => _lookUp(),
    );
    final button = FilledButton(
      onPressed: _isLoading ? null : _lookUp,
      child: _isLoading ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Voir le solde'),
    );

    return Form(
      key: _formKey,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (constraints.maxWidth < 440)
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [field, const SizedBox(height: 12), button])
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: field),
                  const SizedBox(width: 12),
                  Padding(padding: const EdgeInsets.only(top: 2), child: button),
                ],
              ),
            if (_error != null) ...[const SizedBox(height: 16), ReservationNotice(icon: Icons.info_outline, color: Charte.darkRed, message: _error!)],
            if (voucher != null) ...[const SizedBox(height: 18), VoucherBalanceCard(voucher: voucher)],
          ],
        ),
      ),
    );
  }
}

/// The balance of a voucher in a card: the balance in the oval (faded when the voucher can no longer be used), the
/// status in a pill, « sur N € au départ », the code and the end of validity; « Choisir une balade » when active.
class VoucherBalanceCard extends StatelessWidget {
  const VoucherBalanceCard({super.key, required this.voucher});

  final GiftVoucherBalance voucher;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final expiry = DateFormat('d MMMM y', 'fr').format(voucher.expiresAt.toLocal());
    final active = voucher.status == 'active';
    final (label, foreground, background, explanation) = switch (voucher.status) {
      'expired' => ('Expiré', Charte.darkRed, Charte.palePink, 'Ce bon a expiré : il ne peut plus être utilisé.'),
      'exhausted' => ('Épuisé', Charte.muted, const Color(0xffeef1ee), 'Ce bon a été entièrement utilisé.'),
      'cancelled' => ('Annulé', Charte.darkRed, Charte.palePink, 'Ce bon a été annulé : il ne peut plus être utilisé.'),
      _ => (
        'Actif',
        Charte.shadowGreen,
        Charte.paleGreen,
        'Utilisable sur toutes les balades avec paiement en ligne. Saisissez le code au moment de payer une réservation confirmée.',
      ),
    };
    final balance = euros(voucher.balance / 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Charte.line),
        boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Opacity(
                opacity: active ? 1 : 0.4,
                child: PriceOval(amount: voucher.balance / 100, width: 110),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
                      child: Text(
                        label,
                        style: text.labelMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w800, color: foreground),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Solde $balance', style: text.headlineSmall?.copyWith(fontSize: 22, fontWeight: FontWeight.w900)),
                    Text('sur ${euros(voucher.initialAmount / 100)} au départ', style: text.bodySmall),
                    Text(voucher.status == 'expired' ? 'Expiré le $expiry' : 'Valable jusqu\'au $expiry', style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(voucher.code, style: text.labelMedium?.copyWith(color: Charte.muted, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(explanation, style: text.bodyMedium?.copyWith(color: Charte.muted)),
          if (active) ...[const SizedBox(height: 16), CallToActionButton(label: 'Choisir une balade', onPressed: () => context.go('/balades'))],
        ],
      ),
    );
  }
}

/// « Vous avez reçu un bon ? Consultez son solde », with the man with binoculars, at the bottom of the gift voucher page.
class GiftBalanceBand extends StatelessWidget {
  const GiftBalanceBand({super.key});

  static const _binoculars = 'assets/illustrations/homme-jumelles.webp';

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(overline: 'Vous avez reçu un bon ?', title: 'Consultez son solde'),
        const SizedBox(height: 10),
        Text(
          'Le code est inscrit sur le bon. Le solde se garde d\'une balade à l\'autre, jusqu\'à la fin de validité.',
          style: text.bodyMedium?.copyWith(color: Charte.muted),
        ),
      ],
    );
    return PublicGrid(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(child: Image.asset(_binoculars, height: 210)),
                const SizedBox(width: 32),
                Expanded(child: words),
                const SizedBox(width: 48),
                const SizedBox(width: 480, child: VoucherBalanceLookup()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: words),
                    const SizedBox(width: 8),
                    ExcludeSemantics(child: Image.asset(_binoculars, height: 120)),
                  ],
                ),
                const SizedBox(height: 18),
                const VoucherBalanceLookup(),
              ],
            ),
    );
  }
}
