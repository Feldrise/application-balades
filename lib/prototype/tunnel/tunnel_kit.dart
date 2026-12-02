// PROTOTYPE — throwaway (branche proto/tunnel-reservation). Briques A2 communes aux variantes du tunnel.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:flutter/material.dart';

const paleRed = Color(0xffffe4e2);
const paleGreen = Color(0xffe8f3e6);

/// Attend les données factices et se reconstruit quand elles changent.
class TunnelLoaded extends StatelessWidget {
  const TunnelLoaded({super.key, required this.builder});
  final Widget Function(BuildContext) builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([tunnel, tunnelVariant]),
    builder: (context, _) => FutureBuilder<void>(
      future: tunnel.ensure(),
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('Erreur : ${s.error}'));
        if (tunnel.resas == null) return const Center(child: CircularProgressIndicator(color: Pdf.shadow));
        return builder(context);
      },
    ),
  );
}

/// Page publique A2 : la grille, une largeur de lecture, puis le pied de page.
Widget a2Page(BuildContext context, List<Widget> children, {double maxWidth = 1160, bool footer = true, double bottom = 0, ScrollController? controller}) {
  final wide = isWide(context);
  return ListView(
    controller: controller,
    padding: EdgeInsets.only(top: wide ? 40 : 20, bottom: bottom),
    children: [
      Grid(
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
      ),
      if (footer) const Padding(padding: EdgeInsets.only(top: 150), child: SiteFooter()),
    ],
  );
}

Widget pageTitle(BuildContext context, String over, String title, {String? intro}) {
  final wide = isWide(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline(over),
      const SizedBox(height: 8),
      Text(title, style: c.titleFont(wide ? 38 : 27, weight: FontWeight.w900)),
      if (intro != null) ...[const SizedBox(height: 10), Text(intro, style: c.bodyFont(wide ? 17 : 15.5, color: muted))],
    ],
  );
}

Widget backTo(String label, VoidCallback onTap) => tappable(
  Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.arrow_back, size: 18, color: Pdf.shadow),
        const SizedBox(width: 6),
        Text(label, style: c.uiFont(14.5, color: Pdf.shadow)),
      ],
    ),
  ),
  onTap,
);

// --- Statut

Widget statusPill(MockResa r, {double size = 12.5}) {
  final (fg, bg, icon) = switch (r.status) {
    ResaStatus.pending when r.canConfirm => (Pdf.ink, Pdf.yellow, Icons.notifications_active_outlined),
    ResaStatus.pending => (const Color(0xff6b5200), cream, Icons.schedule),
    ResaStatus.confirmed when r.toPay => (const Color(0xff6b5200), cream, Icons.credit_card),
    ResaStatus.confirmed => (Pdf.shadow, paleGreen, Icons.check_circle_outline),
    ResaStatus.waitingList => (const Color(0xff3d4a40), const Color(0xffe9ede8), Icons.hourglass_top),
    ResaStatus.cancelled => (darkRed, paleRed, Icons.block),
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size + 3, color: fg),
        const SizedBox(width: 5),
        Text(
          statusLabel(r),
          style: c.uiFont(size, weight: FontWeight.w800, color: fg),
        ),
      ],
    ),
  );
}

enum NoteKind { info, warn, error, ok }

Widget note(String text, {NoteKind kind = NoteKind.info, IconData? icon}) {
  final (bg, fg, ic) = switch (kind) {
    NoteKind.info => (const Color(0xffeef4ec), Pdf.darkGreen, Icons.info_outline),
    NoteKind.warn => (cream, const Color(0xff6b5200), Icons.hourglass_top),
    NoteKind.error => (paleRed, darkRed, Icons.error_outline),
    NoteKind.ok => (paleGreen, Pdf.shadow, Icons.check_circle_outline),
  };
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon ?? ic, size: 19, color: fg),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: c.bodyFont(14.5, color: kind == NoteKind.error ? darkRed : ink)),
        ),
      ],
    ),
  );
}

// --- Compteurs et participants

Widget roundButton(IconData icon, VoidCallback? onTap) => tappable(
  Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      border: Border.all(color: onTap == null ? lineColor : Pdf.shadow, width: 1.5),
    ),
    child: Icon(icon, size: 20, color: onTap == null ? lineColor : Pdf.shadow),
  ),
  onTap ?? () {},
);

Widget counterRow(FormDraft f, RamblePrice p, {String? label}) {
  final n = f.hasTariffChoice ? f.countFor(p.label) : f.total;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label ?? (f.hasTariffChoice ? p.label : 'Personnes'), style: c.uiFont(16)),
              Text(p.amount == 0 ? 'Gratuit' : euros(p.amount), style: c.bodyFont(14, color: muted)),
            ],
          ),
        ),
        roundButton(Icons.remove, n > 0 && f.total > 1 ? () => f.dec(p) : null),
        SizedBox(
          width: 44,
          child: Text(
            '$n',
            textAlign: TextAlign.center,
            style: c.titleFont(20, weight: FontWeight.w900),
          ),
        ),
        roundButton(Icons.add, f.total < f.max ? () => f.inc(p) : null),
      ],
    ),
  );
}

List<Widget> counters(FormDraft f) {
  final prices = f.ramble.prices.isEmpty ? const [RamblePrice(label: 'Tarif unique', amount: 0)] : f.ramble.prices;
  if (!f.hasTariffChoice) return [counterRow(f, prices.first)];
  return [for (final p in prices) counterRow(f, p)];
}

class NameField extends StatelessWidget {
  const NameField({super.key, required this.label, required this.value, required this.onChanged, this.error, this.keyboard, this.helper});
  final String label, value;
  final ValueChanged<String> onChanged;
  final String? error, helper;
  final TextInputType? keyboard;
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: value,
    onChanged: onChanged,
    keyboardType: keyboard,
    cursorColor: Pdf.shadow,
    style: c.bodyFont(16),
    decoration: fieldDecoration(label, error: error, helper: helper).copyWith(helperMaxLines: 3),
  );
}

Widget tariffChips(FormDraft f, int i) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final p in f.ramble.prices)
      IntrinsicWidth(child: amountChip('${p.label} · ${p.amount == 0 ? 'gratuit' : euros(p.amount)}', f.lines[i].tariff == p.label, () => f.setTariff(i, p), height: 38, fontSize: 13.5, padding: 12)),
  ],
);

Widget checkLine(String label, bool on, VoidCallback onTap) => tappable(
  Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: on ? Pdf.shadow : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: on ? Pdf.shadow : lineColor, width: 1.5),
        ),
        child: on ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
      ),
      const SizedBox(width: 10),
      Flexible(child: Text(label, style: c.bodyFont(15))),
    ],
  ),
  onTap,
);

// --- Montants, carte, bon cadeau

Widget amountLine(String label, String value, {bool strong = false, Color? color, double size = 15.5}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: strong ? c.uiFont(size + 1, color: color ?? ink) : c.bodyFont(size, color: color ?? ink),
        ),
      ),
      Text(
        value,
        style: strong ? c.titleFont(size + 4, weight: FontWeight.w900, color: color ?? ink) : c.uiFont(size, weight: FontWeight.w700, color: color ?? ink),
      ),
    ],
  ),
);

Widget participantAmounts(MockResa r, {double size = 15}) =>
    Column(children: [for (final p in r.participants) amountLine('${p.name}${p.booker ? ' (vous)' : ''} · ${p.tariff}', p.amount == 0 ? 'gratuit' : euros(p.amount), size: size)]);

Widget fakeCard() => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lineColor, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.credit_card, color: Pdf.darkGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Numéro de carte    MM / AA    CVC', style: c.bodyFont(15, color: muted)),
          ),
        ],
      ),
    ),
    const SizedBox(height: 6),
    Text('Prototype : le champ carte Stripe viendrait ici, rien n\'est débité.', style: c.bodyFont(12.5, color: muted)),
  ],
);

/// Saisie du code de bon cadeau, factice. [compact] : un lien qui déplie le champ.
class VoucherBox extends StatefulWidget {
  const VoucherBox({super.key, required this.resa, this.compact = false, this.illustrated = false});
  final MockResa resa;
  final bool compact, illustrated;
  @override
  State<VoucherBox> createState() => _VoucherBoxState();
}

class _VoucherBoxState extends State<VoucherBox> {
  final _ctrl = TextEditingController();
  String? _error;
  late bool _open = !widget.compact;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _use() {
    final e = tunnel.useVoucher(widget.resa, _ctrl.text);
    setState(() => _error = e);
    if (e == null) _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resa;
    final used = [
      for (final v in r.vouchers) ...[
        note(
          'Bon ${v.code.length > 4 ? '••••-${v.code.substring(v.code.length - 4)}' : v.code} : ${cents(v.cents)} utilisés. ${tunnel.voucherBalanceLeft(v.code) - v.cents == 0 ? 'Le bon est épuisé.' : 'Il lui reste ${cents(tunnel.voucherBalanceLeft(v.code) - v.cents)} pour une autre fois.'}',
          kind: NoteKind.ok,
          icon: Icons.card_giftcard,
        ),
        const SizedBox(height: 10),
      ],
    ];
    if (r.dueCents == 0) return Column(children: used);
    if (!_open) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...used,
          tappable(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.card_giftcard, size: 20, color: Pdf.shadow),
                const SizedBox(width: 8),
                Text(
                  r.vouchers.isEmpty ? 'J\'ai un bon cadeau' : 'Utiliser un autre bon',
                  style: c.uiFont(15, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow),
                ),
              ],
            ),
            () => setState(() => _open = true),
          ),
        ],
      );
    }
    final field = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            textCapitalization: TextCapitalization.characters,
            cursorColor: Pdf.shadow,
            style: c.uiFont(16, weight: FontWeight.w700).copyWith(letterSpacing: 1.2),
            decoration: fieldDecoration('Code du bon', hint: 'XXXX-XXXX-XXXX-XXXX', error: _error),
            onSubmitted: (_) => _use(),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(height: 56, child: outlineButton('Utiliser', _use)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...used,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.vouchers.isEmpty ? 'Vous avez un bon cadeau ?' : 'Un autre bon ?', style: c.titleFont(18)),
                  const SizedBox(height: 4),
                  Text('Il paie tout ou partie de ce qui reste ; ce qu\'il lui reste est gardé pour une autre fois.', style: c.bodyFont(14, color: muted)),
                  const SizedBox(height: 12),
                  field,
                  const SizedBox(height: 4),
                  Text('Prototype : tout code vaut 30 €, « GROS » 200 €, « VIDE » épuisé, « EXPI » expiré.', style: c.bodyFont(12, color: muted)),
                ],
              ),
            ),
            if (widget.illustrated && isWide(context)) ...[const SizedBox(width: 16), c.illustration(0, height: 110)],
          ],
        ),
      ],
    );
  }
}

// --- Dates et vignettes

Widget dateBlock(DateTime d, {double size = 56, bool onPhoto = false}) => Container(
  width: size,
  padding: EdgeInsets.symmetric(vertical: size * 0.1),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: onPhoto ? null : Border.all(color: lineColor, width: 1.5),
    boxShadow: onPhoto ? const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2))] : null,
  ),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '${d.day}',
        style: c.titleFont(size * 0.4, weight: FontWeight.w900, color: Pdf.shadow).copyWith(height: 1),
      ),
      Text(
        monthShort(d),
        style: c.uiFont(size * 0.2, weight: FontWeight.w800, color: Pdf.shadow),
      ),
    ],
  ),
);

String monthShort(DateTime d) => const ['JANV', 'FÉVR', 'MARS', 'AVR', 'MAI', 'JUIN', 'JUIL', 'AOÛT', 'SEPT', 'OCT', 'NOV', 'DÉC'][d.month - 1];

Widget thumb(MockResa r, {double width = 112, double height = 84, bool grey = false}) {
  final img = SizedBox(
    width: width,
    height: height,
    child: cover(r.ramble, radius: BorderRadius.circular(12)),
  );
  return Stack(
    children: [
      grey ? ColorFiltered(colorFilter: const ColorFilter.matrix([0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0.33, 0.33, 0.33, 0, 0, 0, 0, 0, 0.6, 0]), child: img) : img,
      Positioned(left: 6, top: 6, child: dateBlock(r.date, size: 40, onPhoto: true)),
    ],
  );
}

/// « La suite » en étapes : (quand, quoi, fait ?).
Widget timeline(List<(String, String, bool)> steps, {int? current}) => Column(
  children: [
    for (final (i, (whenText, what, done)) in steps.indexed)
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? Pdf.shadow : (i == current ? Pdf.yellow : Colors.white),
                      border: Border.all(color: done ? Pdf.shadow : (i == current ? Pdf.ink : lineColor), width: 2),
                    ),
                    child: done
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Center(
                            child: Text(
                              '${i + 1}',
                              style: c.uiFont(11, weight: FontWeight.w900, color: i == current ? Pdf.ink : muted),
                            ),
                          ),
                  ),
                  if (i < steps.length - 1) Expanded(child: Container(width: 2, color: done ? Pdf.shadow : lineColor)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: i < steps.length - 1 ? 18 : 0, top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      whenText,
                      style: c.uiFont(12, weight: FontWeight.w800, color: i == current ? Pdf.ink : muted, spacing: 0.6),
                    ),
                    const SizedBox(height: 2),
                    Text(what, style: c.bodyFont(15, color: done ? muted : ink)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
  ],
);

/// Les étapes d'une réservation, du jour de la réservation à la balade.
List<(String, String, bool)> resaSteps(MockResa r, {bool justBooked = false}) {
  final confirmed = r.status == ResaStatus.confirmed;
  return [
    (justBooked ? 'AUJOURD\'HUI' : 'RÉSERVÉE', 'Vous réservez, sans rien payer.', true),
    (
      'DU ${dayMonth(r.opening).toUpperCase()} AU ${dayMonth(r.deadline).toUpperCase()}',
      r.pays ? 'Vous confirmez qui vient et payez, par carte ou bon cadeau. On vous prévient par email.' : 'Vous confirmez qui vient. On vous prévient par email.',
      confirmed,
    ),
    (
      dateTimeText(r.date).toUpperCase(),
      'Rendez-vous ${r.meetingPoint.isEmpty ? '' : 'à ${r.meetingPoint} '}avec ${r.ramble.guides.isEmpty ? 'votre guide' : r.ramble.guides.map((g) => g.firstName).join(' et ')}.',
      r.isPast && confirmed,
    ),
  ];
}

int? currentStep(MockResa r) => switch (r.status) {
  ResaStatus.pending => 1,
  ResaStatus.confirmed when r.toPay => 1,
  ResaStatus.confirmed => r.isPast ? null : 2,
  _ => null,
};

// --- Surcouches (variante A : feuilles et boîtes de dialogue, dessinées sur la page de fond)

Widget sheetOver(BuildContext context, {required Widget backdrop, required Widget sheet, required VoidCallback onClose}) => Stack(
  children: [
    Positioned.fill(child: IgnorePointer(child: backdrop)),
    Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: const ColoredBox(color: Color(0x8a000000)),
      ),
    ),
    Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * 0.9),
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: sheet,
        ),
      ),
    ),
  ],
);

Widget dialogOver({required Widget backdrop, required Widget dialog}) => Stack(
  children: [
    Positioned.fill(child: IgnorePointer(child: backdrop)),
    const Positioned.fill(child: ColoredBox(color: Color(0x8a000000))),
    Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Material(color: Colors.white, borderRadius: BorderRadius.circular(20), child: dialog),
          ),
        ),
      ),
    ),
  ],
);

Widget missing(BuildContext context) => Center(
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Text('Réservation introuvable dans le prototype.', style: c.bodyFont(16)),
  ),
);

/// Encadré blanc A2 (coins 20 px, ombre douce).
Widget panel({required Widget child, EdgeInsets padding = const EdgeInsets.all(20), Color color = Colors.white}) => Container(
  width: double.infinity,
  padding: padding,
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(20),
    boxShadow: color == Colors.white ? const [BoxShadow(color: Color(0x140b2a10), blurRadius: 24, offset: Offset(0, 8))] : null,
  ),
  child: child,
);

/// Encadré crème à pointillés, comme le ticket du bon cadeau.
Widget ticketBox({required Widget child, EdgeInsets padding = const EdgeInsets.all(20)}) => Container(
  width: double.infinity,
  decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(20)),
  child: DashedBorder(
    color: const Color(0xffd9a400),
    radius: 20,
    width: 2,
    child: Padding(padding: padding, child: child),
  ),
);

/// Lien d'action, sans flèche (la flèche est réservée aux liens qui mènent ailleurs).
Widget actionLink(String label, VoidCallback onTap, {Color color = Pdf.shadow}) => tappable(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      label,
      style: c.uiFont(14.5, color: color).copyWith(decoration: TextDecoration.underline, decorationColor: color),
    ),
  ),
  onTap,
);

Widget sectionLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(text, style: c.titleFont(19)),
);

Widget filetLine() => const Padding(
  padding: EdgeInsets.symmetric(vertical: 16),
  child: Divider(height: 1, color: lineColor),
);
