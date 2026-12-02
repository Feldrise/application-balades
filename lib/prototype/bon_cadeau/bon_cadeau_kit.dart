// PROTOTYPE — throwaway (branche proto/bon-cadeau). Briques communes aux variantes de la page bon cadeau :
// l'aperçu du bon (calqué sur le PDF), le mode d'emploi du PDF, les champs, le paiement factice, le solde factice.
// Rien n'est envoyé à l'API : l'achat s'arrête sur un faux champ carte, le solde répond avec des données inventées.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

const minAmount = 10;
const maxAmount = 300;
const lightGreen = Color(0xffe8f3e6);
const darkRed = Color(0xffb3000c);

String euro(int n) => '$n €';

/// L'expiration d'un bon acheté aujourd'hui : 12 mois.
String expiryText() => DateFormat('d MMMM y', 'fr').format(DateTime.now().add(const Duration(days: 365)));

// ---------------------------------------------------------------------------------------------------------------------
// Le bon en cours de composition, partagé par les variantes (en mémoire seulement).

enum GiftStage { form, payment, paid }

class GiftDraft extends ChangeNotifier {
  int? suggested;
  bool free = false;
  String freeText = '';
  String name = '', email = '', beneficiary = '', message = '';
  bool submitted = false;
  GiftStage stage = GiftStage.form;

  int? get amount => free ? int.tryParse(freeText.trim()) : suggested;
  bool get amountValid => amount != null && amount! >= minAmount && amount! <= maxAmount;

  String? get amountError {
    if (!submitted) return null;
    if (free) return amountValid ? null : 'Un nombre entier d\'euros, de 10 € à 300 €';
    return suggested == null ? 'Choisissez un montant' : null;
  }

  String? get nameError => submitted && name.trim().isEmpty ? 'Indiquez votre nom' : null;
  String? get emailError => submitted && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim()) ? 'Indiquez un email valide' : null;

  /// « Pour Léa, de la part de Victor », comme sur le PDF.
  String get fromLine {
    final b = beneficiary.trim(), n = name.trim();
    final from = n.isEmpty ? '' : 'de la part de $n';
    if (b.isNotEmpty) return from.isEmpty ? 'Pour $b' : 'Pour $b, $from';
    return from.isEmpty ? '' : 'De la part de $n';
  }

  void pick(int value) => update(() {
    suggested = value;
    free = false;
  });

  void pickFree() => update(() {
    free = true;
    suggested = null;
  });

  void update(VoidCallback f) {
    f();
    notifyListeners();
  }

  /// Valide et passe au paiement ; false si un champ manque.
  bool submit() {
    submitted = true;
    final ok = amountValid && nameError == null && emailError == null;
    if (ok) stage = GiftStage.payment;
    notifyListeners();
    return ok;
  }

  void reset() => update(() {
    stage = GiftStage.form;
    submitted = false;
  });
}

final draft = GiftDraft();

// ---------------------------------------------------------------------------------------------------------------------
// Boutons cliquables (ceux de la charte sont des spécimens sans action).

Widget cta(String label, VoidCallback onTap, {IconData? icon}) => tappable(c.ctaButton(label, icon: icon), onTap);

Widget greenButton(String label, VoidCallback? onTap, {IconData? icon}) => FilledButton.icon(
  onPressed: onTap,
  icon: icon == null ? null : Icon(icon, size: 18),
  label: Text(label),
  style: FilledButton.styleFrom(
    backgroundColor: Pdf.shadow,
    foregroundColor: Colors.white,
    minimumSize: const Size(0, 52),
    padding: const EdgeInsets.symmetric(horizontal: 22),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: c.uiFont(16),
  ),
);

Widget outlineButton(String label, VoidCallback? onTap, {IconData? icon}) => OutlinedButton.icon(
  onPressed: onTap,
  icon: icon == null ? null : Icon(icon, size: 18),
  label: Text(label),
  style: OutlinedButton.styleFrom(
    foregroundColor: Pdf.shadow,
    side: const BorderSide(color: Pdf.shadow, width: 1.5),
    minimumSize: const Size(0, 52),
    padding: const EdgeInsets.symmetric(horizontal: 22),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: c.uiFont(16),
  ),
);

/// Mot surligné en jaune dans un titre, comme « la date » du bandeau de l'accueil.
TextSpan highlighted(String text, TextStyle style) => TextSpan(
  text: text,
  style: style.copyWith(background: Paint()..color = Pdf.yellow),
);

// ---------------------------------------------------------------------------------------------------------------------
// L'aperçu du bon, calqué sur le ticket du PDF : cadre vert, talon à droite derrière des pointillés,
// montant dans l'ovale, étiquette « À OFFRIR » de travers, code sur fond crème.

class VoucherPreview extends StatelessWidget {
  const VoucherPreview({super.key, required this.amount, this.fromLine = '', this.message = '', this.code = 'XXXX-XXXX-XXXX-XXXX', this.label = 'À OFFRIR', this.validity, this.placeholder = false});

  final String amount, fromLine, message, code, label;
  final String? validity;

  /// Montant pas encore choisi : l'ovale est estompé.
  final bool placeholder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, cons) {
      final w = cons.maxWidth.clamp(280.0, 620.0);
      final s = w / 560;
      double f(double size, double min) => (size * s).clamp(min, size);
      final stubW = w * 0.32;
      final pad = f(26, 14);
      return SizedBox(
        width: w,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(f(22, 14)),
            border: Border.all(color: c.accent, width: f(4, 3)),
            boxShadow: const [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 10))],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(pad, pad * 0.85, pad * 0.6, pad * 0.8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        pdfLogoImage(height: f(40, 24)),
                        SizedBox(height: f(10, 6)),
                        Text(
                          'BON CADEAU',
                          style: c.titleFont(f(30, 19), weight: FontWeight.w900, color: Pdf.darkGreen),
                        ),
                        if (fromLine.isNotEmpty) ...[
                          SizedBox(height: f(6, 4)),
                          Text(
                            fromLine,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: c.uiFont(f(16, 12.5), color: Pdf.text),
                          ),
                        ],
                        if (message.trim().isNotEmpty) ...[
                          SizedBox(height: f(6, 4)),
                          Text(
                            '« ${message.trim()} »',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: c.bodyFont(f(14, 11.5), style: FontStyle.italic, color: Pdf.text),
                          ),
                        ],
                        SizedBox(height: f(16, 10)),
                        Row(
                          children: [
                            Text(
                              'CODE',
                              style: c.uiFont(f(11, 9), weight: FontWeight.w400, color: Pdf.grey),
                            ),
                            SizedBox(width: f(10, 6)),
                            Flexible(
                              child: DashedBorder(
                                color: Pdf.yellow,
                                radius: 6,
                                width: 1.5,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: f(10, 6), vertical: f(6, 4)),
                                  decoration: BoxDecoration(color: Pdf.codeFill, borderRadius: BorderRadius.circular(6)),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      code,
                                      style: c.titleFont(f(18, 13), weight: FontWeight.w900, color: Pdf.ink),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: f(8, 6)),
                        Text('Valable jusqu\'au ${validity ?? expiryText()} sur toutes les balades avec paiement en ligne', style: c.bodyFont(f(12, 10), color: Pdf.grey)),
                      ],
                    ),
                  ),
                ),
                const _VDash(),
                SizedBox(
                  width: stubW,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(left: stubW * 0.12, top: f(26, 14), child: Disc(Pdf.yellow, f(16, 10))),
                      Positioned(right: stubW * 0.12, top: f(48, 26), child: Disc(Pdf.cyan, f(11, 7))),
                      Positioned(right: stubW * 0.2, bottom: f(26, 14), child: Disc(Pdf.pink, f(14, 9))),
                      Opacity(
                        opacity: placeholder ? 0.35 : 1,
                        child: oval(amount, width: stubW * 0.82),
                      ),
                      Positioned(
                        left: stubW * 0.1,
                        bottom: f(52, 28),
                        child: Transform.rotate(
                          angle: 0.16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            color: Colors.white,
                            child: Text(
                              label,
                              style: c.titleFont(f(19, 12), weight: FontWeight.w900, color: Pdf.red),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// L'aperçu du bon en cours de composition, mis à jour à chaque frappe.
Widget liveVoucher({int fallback = 50}) => ListenableBuilder(
  listenable: draft,
  builder: (context, _) {
    final a = draft.amountValid ? draft.amount! : null;
    return VoucherPreview(amount: euro(a ?? fallback), placeholder: a == null, fromLine: draft.fromLine, message: draft.message);
  },
);

class _VDash extends StatelessWidget {
  const _VDash();
  @override
  Widget build(BuildContext context) => SizedBox(width: 2, child: CustomPaint(painter: _VDashPainter()));
}

class _VDashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c.accent
      ..strokeWidth = 2;
    for (var y = 6.0; y < size.height - 6; y += 12) {
      canvas.drawLine(Offset(1, y), Offset(1, (y + 7).clamp(0, size.height - 6)), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------------------------------------------------
// Mode d'emploi, repris du PDF : un guide par étape, numéro dans une pastille vert / cyan / rouge.

const howSteps = [
  (0, Pdf.logoGreen, 'Choisissez une balade', 'avec paiement en ligne sur balades.baladeecologique.com, et réservez.'),
  (1, Pdf.cyan, 'Saisissez le code', 'au moment de payer, une fois votre réservation confirmée.'),
  (2, Pdf.red, 'Gardez le solde', 'Le bon paie tout ou partie de la réservation, son solde sert pour une prochaine balade.'),
];

Widget stepNumber(int n, Color color, {double size = 30}) => Container(
  width: size,
  height: size,
  alignment: Alignment.center,
  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  child: Text(
    '$n',
    style: c.titleFont(size * 0.5, weight: FontWeight.w900, color: Colors.white),
  ),
);

/// Les trois étapes en colonnes (desktop) ou en lignes illustration + texte (mobile, ou [compact]).
Widget howItWorks(BuildContext context, {bool compact = false, double illustration = 200}) {
  final wide = isWide(context) && !compact;
  if (wide) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (art, color, title, text)) in howSteps.indexed) ...[
          if (i > 0) const SizedBox(width: 32),
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: illustration,
                  child: c.illustration(art, height: illustration),
                ),
                const SizedBox(height: 14),
                stepNumber(i + 1, color, size: 34),
                const SizedBox(height: 10),
                Text(title, textAlign: TextAlign.center, style: c.titleFont(19)),
                const SizedBox(height: 4),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: c.bodyFont(15.5, color: muted),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
  return Column(
    children: [
      for (final (i, (art, color, title, text)) in howSteps.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: compact ? 64 : 96,
                child: c.illustration(art, height: compact ? 80 : 120),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        stepNumber(i + 1, color, size: 24),
                        const SizedBox(width: 8),
                        Flexible(child: Text(title, style: c.titleFont(compact ? 16 : 17.5))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(text, style: c.bodyFont(compact ? 14 : 15, color: muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------------------------------------------------
// Atouts et questions fréquentes

const perks = [
  (Icons.euro, 'Le montant de votre choix', 'De 10 € à 300 €.'),
  (Icons.event_available, 'Valable 12 mois', 'Sur toutes les balades avec paiement en ligne, quel que soit le guide.'),
  (Icons.picture_as_pdf_outlined, 'Reçu tout de suite', 'Par email, avec le code et un PDF à imprimer.'),
];

Widget perksRow(BuildContext context) {
  final items = [
    for (final (icon, title, text) in perks)
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Pdf.darkGreen, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: c.uiFont(16, weight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(text, style: c.bodyFont(14.5, color: muted)),
              ],
            ),
          ),
        ],
      ),
  ];
  if (isWide(context)) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, w) in items.indexed) ...[if (i > 0) const SizedBox(width: 32), Expanded(child: w)],
      ],
    );
  }
  return Column(
    children: [
      for (final (i, w) in items.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 16),
          child: w,
        ),
    ],
  );
}

const faqs = [
  ('Combien de temps est-il valable ?', '12 mois à partir de l\'achat. La date est écrite sur le bon.'),
  ('Sur quelles balades ?', 'Toutes les balades avec paiement en ligne, quel que soit le guide. C\'est indiqué sur la fiche de chaque balade.'),
  ('Et si la balade coûte moins cher que le bon ?', 'Le solde reste sur le bon, pour une prochaine balade. On peut le consulter à tout moment avec le code.'),
  ('Et si elle coûte plus cher ?', 'Le bon paie une partie de la réservation, le reste se paie par carte.'),
  ('Comment le bon arrive-t-il ?', 'Par email, dans les minutes qui suivent le paiement : le code, et un PDF à imprimer ou à transférer.'),
  ('Peut-on se le faire rembourser ?', 'Non, un bon cadeau n\'est jamais remboursé.'),
];

class FaqList extends StatefulWidget {
  const FaqList({super.key, this.items = faqs});
  final List<(String, String)> items;
  @override
  State<FaqList> createState() => _FaqListState();
}

class _FaqListState extends State<FaqList> {
  final _open = <int>{};
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, (q, a)) in widget.items.indexed)
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: lineColor)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tappable(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(q, style: c.uiFont(16.5, weight: FontWeight.w800)),
                      ),
                      Icon(_open.contains(i) ? Icons.remove : Icons.add, color: Pdf.shadow),
                    ],
                  ),
                ),
                () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
              ),
              if (_open.contains(i))
                Padding(
                  padding: const EdgeInsets.only(bottom: 16, right: 32),
                  child: Text(a, style: c.bodyFont(15.5, color: muted)),
                ),
            ],
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------------------------------------------------
// Champs dans la charte : contour arrondi 12 px, 2 px vert ombre au focus, 2 px rouge foncé en erreur.

InputDecoration fieldDecoration(String label, {String? helper, String? error, String? suffix, String? hint}) => InputDecoration(
  labelText: label,
  hintText: hint,
  helperText: helper,
  errorText: error,
  suffixText: suffix,
  labelStyle: c.bodyFont(15.5, color: muted),
  floatingLabelStyle: c.uiFont(14, color: Pdf.shadow),
  helperStyle: c.bodyFont(13, color: muted),
  errorStyle: c.bodyFont(13, color: darkRed),
  hintStyle: c.bodyFont(15.5, color: lineColor),
  filled: true,
  fillColor: Colors.white,
  alignLabelWithHint: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: lineColor, width: 1.5),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Pdf.shadow, width: 2),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: darkRed, width: 2),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: darkRed, width: 2),
  ),
);

/// Champ texte branché sur le brouillon partagé.
class DraftField extends StatelessWidget {
  const DraftField({super.key, required this.label, required this.read, required this.write, this.error, this.helper, this.maxLength, this.maxLines = 1, this.keyboard, this.suffix, this.hint});
  final String label;
  final String Function() read;
  final void Function(String) write;
  final String? Function()? error;
  final String? helper, suffix, hint;
  final int? maxLength;
  final int maxLines;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => TextFormField(
      initialValue: read(),
      onChanged: (v) => draft.update(() => write(v)),
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboard,
      cursorColor: Pdf.shadow,
      style: c.bodyFont(16),
      decoration: fieldDecoration(label, helper: helper, error: error?.call(), suffix: suffix, hint: hint),
    ),
  );
}

Widget beneficiaryField() => DraftField(label: 'Pour qui ? (prénom ou nom)', maxLength: 60, read: () => draft.beneficiary, write: (v) => draft.beneficiary = v);
Widget messageField({String label = 'Votre message'}) => DraftField(label: label, maxLength: 280, maxLines: 4, read: () => draft.message, write: (v) => draft.message = v);
Widget nameField() =>
    DraftField(label: 'Votre nom *', maxLength: 60, read: () => draft.name, write: (v) => draft.name = v, error: () => draft.nameError, helper: 'Écrit sur le bon : « de la part de … »');
Widget emailField() => DraftField(
  label: 'Votre email *',
  keyboard: TextInputType.emailAddress,
  read: () => draft.email,
  write: (v) => draft.email = v,
  error: () => draft.emailError,
  helper: 'Le bon vous y est envoyé, à vous de le transmettre',
);
Widget freeAmountField() => DraftField(
  label: 'Montant en euros',
  keyboard: TextInputType.number,
  suffix: '€',
  read: () => draft.freeText,
  write: (v) => draft.freeText = v,
  error: () => draft.amountError,
  helper: 'De 10 € à 300 €, en euros entiers',
);

/// Pastilles de montant : vert ombre plein une fois choisie.
Widget amountChip(String label, bool on, VoidCallback onTap, {double height = 52, double fontSize = 18, double padding = 20}) => tappable(
  AnimatedContainer(
    duration: const Duration(milliseconds: 120),
    height: height,
    padding: EdgeInsets.symmetric(horizontal: padding),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: on ? Pdf.shadow : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: on ? Pdf.shadow : lineColor, width: 1.5),
    ),
    child: Text(
      label,
      style: c.uiFont(fontSize, weight: FontWeight.w900, color: on ? Colors.white : ink),
    ),
  ),
  onTap,
);

Widget groupLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(text, style: c.titleFont(18)),
);

// ---------------------------------------------------------------------------------------------------------------------
// Paiement factice et succès : la suite du formulaire actuel, dans la charte.

class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final wide = isWide(context);
      final body = draft.stage == GiftStage.paid ? _success(context) : _payment(context, wide);
      return ListView(
        padding: EdgeInsets.only(top: wide ? 48 : 28),
        children: [
          Grid(
            child: Center(
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: body),
            ),
          ),
          const Padding(padding: EdgeInsets.only(top: 96), child: SiteFooter()),
        ],
      );
    },
  );

  Widget _payment(BuildContext context, bool wide) {
    final a = draft.amount!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        overline('Bon cadeau · paiement'),
        const SizedBox(height: 8),
        Text('Plus qu\'à payer', style: c.titleFont(wide ? 34 : 25)),
        const SizedBox(height: 20),
        VoucherPreview(amount: euro(a), fromLine: draft.fromLine, message: draft.message),
        const SizedBox(height: 16),
        Text('Envoyé à ${draft.email.trim()} dès le paiement confirmé.', style: c.bodyFont(15, color: muted)),
        const SizedBox(height: 24),
        Text('Carte bancaire', style: c.titleFont(18)),
        const SizedBox(height: 10),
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
        Text('Prototype : le champ carte Stripe actuel viendrait ici, rien n\'est débité.', style: c.bodyFont(13, color: muted)),
        const SizedBox(height: 24),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            cta('Payer ${euro(a)}', () => draft.update(() => draft.stage = GiftStage.paid), icon: Icons.lock_outline),
            outlineButton('Modifier le bon', draft.reset),
          ],
        ),
      ],
    );
  }

  Widget _success(BuildContext context) => Column(
    children: [
      c.illustration(1, height: 200),
      const SizedBox(height: 20),
      Text(
        'Merci, votre bon est en route !',
        textAlign: TextAlign.center,
        style: c.titleFont(isWide(context) ? 34 : 26, weight: FontWeight.w900),
      ),
      const SizedBox(height: 12),
      Text(
        'Il arrive par email à ${draft.email.trim()} dans quelques minutes, avec son code et un PDF à imprimer. Pensez à regarder vos courriers indésirables.',
        textAlign: TextAlign.center,
        style: c.bodyFont(16, color: muted),
      ),
      const SizedBox(height: 28),
      Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          greenButton('Voir les balades', () => context.go('/balades')),
          outlineButton('Offrir un autre bon', () {
            draft.reset();
            draft.update(() => draft.message = draft.beneficiary = '');
          }),
        ],
      ),
    ],
  );
}

// ---------------------------------------------------------------------------------------------------------------------
// Consultation du solde, factice : tout code répond. « EXPI » donne un bon expiré, « VIDE » un bon épuisé.

class BalanceResult {
  const BalanceResult(this.code, this.balance, this.initial, this.status);
  final String code, status;
  final int balance, initial;
}

BalanceResult fakeLookup(String raw) {
  final code = raw.trim().toUpperCase();
  if (code.contains('EXPI')) return BalanceResult(code, 15, 50, 'expired');
  if (code.contains('VIDE')) return BalanceResult(code, 0, 30, 'exhausted');
  return BalanceResult(code.isEmpty ? 'K7QM-2XPA-9RTB-4WHN' : code, 25, 50, 'active');
}

class BalanceLookup extends StatefulWidget {
  const BalanceLookup({super.key, this.compact = false, this.onDark = false});
  final bool compact;
  final bool onDark;
  @override
  State<BalanceLookup> createState() => _BalanceLookupState();
}

class _BalanceLookupState extends State<BalanceLookup> {
  final _code = TextEditingController();
  BalanceResult? _result;
  bool _missing = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _look() => setState(() {
    _missing = _code.text.trim().isEmpty;
    _result = _missing ? null : fakeLookup(_code.text);
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: _code,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      cursorColor: Pdf.shadow,
      onSubmitted: (_) => _look(),
      style: c.uiFont(17, weight: FontWeight.w900, spacing: 1),
      decoration: fieldDecoration('Code du bon', hint: 'XXXX-XXXX-XXXX-XXXX', error: _missing ? 'Indiquez le code inscrit sur le bon' : null),
    );
    final button = greenButton('Voir le solde', _look);
    final narrow = MediaQuery.sizeOf(context).width < 560;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (narrow)
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [field, const SizedBox(height: 12), button])
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: field),
              const SizedBox(width: 12),
              button,
            ],
          ),
        const SizedBox(height: 6),
        Text('Prototype : tout code répond ; essayez « EXPI » ou « VIDE ».', style: c.bodyFont(12.5, color: muted)),
        if (_result != null) ...[const SizedBox(height: 18), BalanceCard(result: _result!)],
      ],
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.result});
  final BalanceResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final (label, fg, bg, text) = switch (r.status) {
      'expired' => ('Expiré', darkRed, const Color(0xffffe4e2), 'Ce bon a expiré le 1 octobre 2026 : il ne peut plus être utilisé.'),
      'exhausted' => ('Épuisé', muted, const Color(0xffeef1ee), 'Ce bon a été entièrement utilisé.'),
      _ => ('Actif', Pdf.shadow, lightGreen, 'Valable jusqu\'au ${expiryText()}, sur toutes les balades avec paiement en ligne. Saisissez le code au moment de payer.'),
    };
    final active = r.status == 'active';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Opacity(opacity: active ? 1 : 0.4, child: oval(euro(r.balance), width: 110)),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
                      child: Text(
                        label,
                        style: c.uiFont(13, weight: FontWeight.w800, color: fg),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Solde ${euro(r.balance)}', style: c.titleFont(22, weight: FontWeight.w900)),
                    Text('sur ${euro(r.initial)} au départ', style: c.bodyFont(14, color: muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            r.code,
            style: c.uiFont(14, weight: FontWeight.w800, color: muted, spacing: 1),
          ),
          const SizedBox(height: 4),
          Text(text, style: c.bodyFont(15, color: muted)),
          if (active) ...[const SizedBox(height: 16), cta('Choisir une balade', () => context.go('/balades'))],
        ],
      ),
    );
  }
}
