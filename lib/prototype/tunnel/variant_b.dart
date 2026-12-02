// PROTOTYPE — throwaway (branche proto/tunnel-reservation).
// B · Pages A2 : le même parcours et les mêmes appels à l'API que A, mais chaque étape devient une page de la grille A2
// au lieu d'une feuille ou d'une boîte de dialogue, avec la balade toujours visible (récap à droite sur desktop) et
// « la suite » racontée en étapes datées. Mes réservations est trié par ce qui reste à faire.
// Retouches de structure, sans changer le parcours :
// - le formulaire : le tarif se choisit aux compteurs seulement (plus de choix par ligne), « Je participe » remplace
//   « C'est moi qui réserve » sur la première ligne ;
// - « Réservation enregistrée » et « Paiement réussi » deviennent des pages, avec la créatrice ;
// - le détail : une carte « où en est-on » avec l'action, puis qui vient et le paiement ; rendez-vous et guide à droite ;
// - la confirmation : une page « Qui vient le … ? » au lieu d'une feuille ;
// - le paiement : le récap façon ticket à droite, le bon cadeau avant la carte.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:balade/prototype/tunnel/tunnel_kit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Deux colonnes sur desktop (le contenu, puis un encart de 380 px), une seule sur mobile avec l'encart [asideFirst] ou après.
Widget twoColumns(BuildContext context, {required List<Widget> main, required Widget aside, bool asideFirst = false}) {
  if (!isWide(context)) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (asideFirst) ...[aside, const SizedBox(height: 28)],
        ...main,
        if (!asideFirst) ...[const SizedBox(height: 32), aside],
      ],
    );
  }
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: main),
      ),
      const SizedBox(width: 48),
      SizedBox(width: 380, child: aside),
    ],
  );
}

/// Barre fixe en bas sur mobile : un montant et un bouton.
Widget bottomBar(BuildContext context, {required String label, required String amount, required Widget button}) => Container(
  decoration: const BoxDecoration(
    color: Colors.white,
    border: Border(top: BorderSide(color: lineColor)),
    boxShadow: [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 16, offset: Offset(0, -4))],
  ),
  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
  child: Row(
    children: [
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(amount, style: c.titleFont(20, weight: FontWeight.w900)),
            Text(label, style: c.uiFont(12.5, color: muted)),
          ],
        ),
      ),
      Padding(padding: const EdgeInsets.only(right: 4, bottom: 4), child: button),
    ],
  ),
);

// --- Réserver : briques du formulaire, reprises par C

/// La balade en bref, en haut du formulaire sur mobile.
Widget rambleStrip(Ramble r) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    SizedBox(width: 96, height: 72, child: cover(r, radius: BorderRadius.circular(12))),
    const SizedBox(width: 14),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.title, style: c.titleFont(17), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text('${dateTimeText(local(r))}${duration(r).isEmpty ? '' : ' · ${duration(r)}'}', style: c.bodyFont(14, color: muted)),
          if ((r.location ?? '').isNotEmpty) Text(r.location!, style: c.bodyFont(14, color: muted)),
        ],
      ),
    ),
  ],
);

List<Widget> formCounters(FormDraft f) => [
  sectionLabel('Combien êtes-vous ?'),
  ...counters(f),
  if (f.ramble.placesLeft != null) ...[
    const SizedBox(height: 6),
    Text(
      isFew(f.ramble) ? 'Plus que ${f.ramble.placesLeft} places sur cette date.' : '${f.ramble.placesLeft} places restantes · ${f.max} personnes au plus par réservation.',
      style: c.bodyFont(13.5, color: muted),
    ),
  ],
];

List<Widget> formParticipants(BuildContext context, FormDraft f) {
  final wide = isWide(context);
  return [
    sectionLabel('Les participants'),
    Text('Prénom et nom de chacun, pour la liste du guide.', style: c.bodyFont(14, color: muted)),
    const SizedBox(height: 12),
    checkLine('Je participe moi-même', f.lines.first.booker, () => f.setBooker(0, !f.lines.first.booker)),
    const SizedBox(height: 14),
    for (final (i, l) in f.lines.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(i == 0 && l.booker ? 'Vous' : 'Participant ${i + 1}', style: c.uiFont(14)),
                if (f.hasTariffChoice) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(99)),
                    child: Text('${l.tariff} · ${euros(l.amount)}', style: c.uiFont(12, color: Pdf.shadow)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: NameField(key: ValueKey('b-f-${identityHashCode(l)}'), label: 'Prénom', value: l.first, error: f.lineError(l, 'first'), onChanged: (v) => f.update(() => l.first = v)),
                ),
                SizedBox(width: wide ? 14 : 10),
                Expanded(
                  child: NameField(key: ValueKey('b-l-${identityHashCode(l)}'), label: 'Nom', value: l.last, error: f.lineError(l, 'last'), onChanged: (v) => f.update(() => l.last = v)),
                ),
              ],
            ),
          ],
        ),
      ),
  ];
}

List<Widget> formContact(FormDraft f) => [
  sectionLabel('Vos coordonnées'),
  NameField(
    label: 'Votre email',
    value: f.email,
    keyboard: TextInputType.emailAddress,
    error: f.emailError,
    helper: 'Pour la confirmation et le rappel. Les participants n\'ont pas besoin d\'email.',
    onChanged: (v) => f.update(() => f.email = v),
  ),
  const SizedBox(height: 14),
  NameField(label: 'Téléphone (facultatif)', value: f.phone, keyboard: TextInputType.phone, helper: 'Le guide vous appelle en cas d\'imprévu.', onChanged: (v) => f.update(() => f.phone = v)),
];

List<Widget> formHow(Ramble r) => [
  sectionLabel('Comment ça se passe'),
  timeline(resaSteps(MockResa(id: 0, ramble: r, date: local(r), status: ResaStatus.pending, participants: []), justBooked: true), current: 0),
];

/// Le récap de la réservation en cours : la balade, les places choisies, le total, le bouton.
Widget recapAside(BuildContext context, Ramble r, FormDraft f, {Widget? button}) {
  final groups = <String, (int, double)>{};
  for (final l in f.lines) {
    final g = groups[l.tariff];
    groups[l.tariff] = ((g?.$1 ?? 0) + 1, l.amount);
  }
  return panel(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: cover(r, radius: const BorderRadius.vertical(top: Radius.circular(20))),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              overline(dateTimeText(local(r))),
              const SizedBox(height: 6),
              Text(r.title, style: c.titleFont(20)),
              const SizedBox(height: 10),
              guidesLine(r, size: 26),
              const SizedBox(height: 8),
              if ((r.location ?? '').isNotEmpty) metaLine(Icons.place_outlined, r.location!),
              filetLine(),
              for (final e in groups.entries) amountLine('${e.value.$1} × ${f.hasTariffChoice ? e.key : 'personne'}', e.value.$2 == 0 ? 'gratuit' : euros(e.value.$1 * e.value.$2), size: 15),
              const SizedBox(height: 6),
              amountLine('Total estimé', cents(f.estimatedCents), strong: true),
              const SizedBox(height: 4),
              Text('Rien à payer aujourd\'hui : vous payez en confirmant, 3 jours avant${r.paymentEnabled ? ', par carte ou bon cadeau' : ''}.', style: c.bodyFont(13.5, color: muted)),
              if (button != null) ...[const SizedBox(height: 16), SizedBox(width: double.infinity, child: button)],
            ],
          ),
        ),
      ],
    ),
  );
}

void submitForm(BuildContext context, FormDraft f) {
  if (!f.valid) {
    f.update(() => f.showErrors = true);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Il manque un prénom, un nom ou l\'email.')));
    return;
  }
  final created = tunnel.submit(f);
  go(context, '/mes-reservations/${created.id}/reservee');
}

class ReserveB extends StatelessWidget {
  const ReserveB({super.key, required this.r});
  final Ramble r;

  @override
  Widget build(BuildContext context) {
    final f = tunnel.formFor(r);
    return ListenableBuilder(
      listenable: f,
      builder: (context, _) {
        final wide = isWide(context);
        final button = cta(f.waitingList ? 'Liste d\'attente · ${people(f.total)}' : 'Réserver · ${people(f.total)}', () => submitForm(context, f));
        final main = [
          if (!wide) ...[rambleStrip(r), const SizedBox(height: 28)],
          ...formCounters(f),
          const SizedBox(height: 32),
          ...formParticipants(context, f),
          const SizedBox(height: 18),
          ...formContact(f),
          const SizedBox(height: 32),
          if (f.waitingList) ...[
            note('Il n\'y a pas assez de places pour vous tous : toute la réservation passe en liste d\'attente, et passera en entier dès que la place le permettra.', kind: NoteKind.warn),
            const SizedBox(height: 24),
          ],
          ...formHow(r),
          if (!wide) ...[const SizedBox(height: 28), SizedBox(width: double.infinity, child: button)],
        ];
        final page = a2Page(context, [
          backTo(wide ? r.title : 'Retour à la balade', () => go(context, '/balades/${r.id}')),
          pageTitle(context, 'Réservation', wide ? 'Qui vient ?' : 'Qui vient ?'),
          SizedBox(height: wide ? 32 : 20),
          wide
              ? twoColumns(
                  context,
                  main: main,
                  aside: recapAside(context, r, f, button: button),
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: main),
        ]);
        if (wide) return page;
        return Column(
          children: [
            Expanded(child: page),
            bottomBar(context, label: 'estimé · rien à payer aujourd\'hui', amount: cents(f.estimatedCents), button: cta('Réserver', () => submitForm(context, f))),
          ],
        );
      },
    );
  }
}

// --- Réservée : une page

class BookedB extends StatelessWidget {
  const BookedB({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final wide = isWide(context);
    final title = switch (r.status) {
      ResaStatus.waitingList => 'Vous êtes en liste d\'attente',
      ResaStatus.confirmed => 'C\'est réservé et confirmé !',
      _ => 'C\'est réservé !',
    };
    return a2Page(context, maxWidth: 680, [
      Center(child: c.illustration(1, height: wide ? 190 : 150)),
      const SizedBox(height: 16),
      Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: c.titleFont(wide ? 38 : 28, weight: FontWeight.w900),
        ),
      ),
      const SizedBox(height: 10),
      Center(
        child: Text(
          'Un récapitulatif part à ${r.email}. Pensez à regarder vos courriers indésirables.',
          textAlign: TextAlign.center,
          style: c.bodyFont(16, color: muted),
        ),
      ),
      const SizedBox(height: 28),
      ticketBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                thumb(r, width: 104, height: 78),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: c.titleFont(18)),
                      const SizedBox(height: 4),
                      Text(dateTimeText(r.date), style: c.bodyFont(14.5)),
                      Text(r.participants.map((p) => p.first).join(', '), style: c.bodyFont(14.5, color: muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            amountLine('Total estimé', cents(r.totalCents), strong: true),
            Text(r.pays ? 'À payer en confirmant, par carte ou bon cadeau.' : 'Rien à payer en ligne.', style: c.bodyFont(13.5, color: muted)),
          ],
        ),
      ),
      const SizedBox(height: 32),
      if (r.status == ResaStatus.waitingList)
        note('Toute votre réservation passera en entier dès que des places se libèrent. On vous écrit à ce moment-là.', kind: NoteKind.warn)
      else ...[
        sectionLabel('La suite'),
        timeline(resaSteps(r, justBooked: true), current: currentStep(r)),
      ],
      const SizedBox(height: 32),
      Wrap(
        spacing: 18,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [greenButton('Voir ma réservation', () => go(context, '/mes-reservations/${r.id}')), arrowLink('Retour au programme', () => context.go('/balades'))],
      ),
      const SizedBox(height: 12),
      Text('Vous la retrouverez dans « Mes réservations », en vous connectant avec cet email.', style: c.bodyFont(13.5, color: muted)),
    ]);
  }
}

// --- Mes réservations : triées par ce qui reste à faire

class ReservationsB extends StatelessWidget {
  const ReservationsB({super.key});

  @override
  Widget build(BuildContext context) {
    final all = tunnel.resas!;
    final todo = all.where((r) => r.actionNeeded).toList();
    final upcoming = all.where((r) => !r.actionNeeded && !r.isPast && r.status != ResaStatus.cancelled).toList();
    final past = all.where((r) => !r.actionNeeded && (r.isPast || r.status == ResaStatus.cancelled)).toList();
    final wide = isWide(context);

    Widget row(MockResa r, {bool dim = false}) => tappable(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            thumb(r, width: wide ? 132 : 100, height: wide ? 96 : 76, grey: dim),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: c.titleFont(wide ? 19 : 17, color: dim ? muted : ink)),
                  const SizedBox(height: 3),
                  Text('${dayShortText(r.date)} · ${hourText(r.date)}${r.place.isEmpty ? '' : ' · ${r.place}'}', style: c.bodyFont(14, color: muted)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      statusPill(r),
                      Text('${participantsText(r.participants.length)} · ${cents(r.totalCents)}', style: c.bodyFont(14, color: muted)),
                    ],
                  ),
                  if (!dim) ...[const SizedBox(height: 6), Text(nextStepText(r), style: c.bodyFont(14))],
                ],
              ),
            ),
            if (wide)
              const Padding(
                padding: EdgeInsets.only(top: 30),
                child: Icon(Icons.chevron_right, color: muted),
              ),
          ],
        ),
      ),
      () => go(context, '/mes-reservations/${r.id}'),
    );

    return a2Page(context, maxWidth: 860, [
      pageTitle(context, 'Votre espace', 'Mes réservations', intro: 'Connecté avec claire.martin@exemple.fr'),
      const SizedBox(height: 28),
      if (all.isEmpty) ...[
        Center(child: c.illustration(0, height: 150)),
        const SizedBox(height: 12),
        Center(child: Text('Pas encore de réservation', style: c.titleFont(22))),
        const SizedBox(height: 16),
        Center(child: cta('Voir le programme', () => context.go('/balades'))),
      ],
      if (todo.isNotEmpty) ...[
        overline('À faire maintenant'),
        const SizedBox(height: 12),
        for (final r in todo) ...[
          ticketBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                row(r),
                const SizedBox(height: 12),
                Align(
                  alignment: wide ? Alignment.centerRight : Alignment.centerLeft,
                  child: r.canConfirm
                      ? cta(r.pays ? 'Confirmer et payer' : 'Confirmer', () => go(context, '/mes-reservations/${r.id}/confirmer'))
                      : cta('Payer ${cents(r.dueCents)}', () => go(context, '/mes-reservations/${r.id}/paiement')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 24),
      ],
      if (upcoming.isNotEmpty) ...[
        overline('À venir'),
        const SizedBox(height: 8),
        for (final (i, r) in upcoming.indexed) ...[if (i > 0) filetLine() else const SizedBox(height: 8), row(r)],
        const SizedBox(height: 40),
      ],
      if (past.isNotEmpty) ...[
        overline('Passées et annulées', color: muted),
        const SizedBox(height: 8),
        for (final (i, r) in past.indexed) ...[if (i > 0) filetLine() else const SizedBox(height: 8), row(r, dim: true)],
      ],
    ]);
  }
}

// --- Ma réservation

class ReservationB extends StatelessWidget {
  const ReservationB({super.key, required this.resa, this.confirmPath = 'confirmer'});
  final MockResa resa;

  /// C remplace la page de confirmation par « Confirmer et payer ».
  final String confirmPath;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final wide = isWide(context);
    final guides = r.ramble.guides;
    final editable = r.status != ResaStatus.cancelled && !r.paid && !r.isPast;

    final where = panel(
      color: const Color(0xffeef4ec),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          overline('Rendez-vous'),
          const SizedBox(height: 6),
          Text(dateTimeText(r.date), style: c.titleFont(18)),
          const SizedBox(height: 4),
          Text(r.meetingPoint.isEmpty ? 'Lieu communiqué par le guide' : r.meetingPoint, style: c.bodyFont(15)),
          const SizedBox(height: 10),
          arrowLink('Ouvrir dans Maps', () {}),
          if (guides.isNotEmpty) ...[
            filetLine(),
            overline(guides.length > 1 ? 'Vos guides' : 'Votre guide'),
            const SizedBox(height: 10),
            for (final g in guides)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    guideAvatar(g, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(guideName(g), style: c.uiFont(15.5)),
                          Wrap(spacing: 14, children: [actionLink('Appeler', () {}), actionLink('Écrire', () {})]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if ((r.ramble.equipmentNeeded ?? '').isNotEmpty) ...[filetLine(), overline('À prévoir'), const SizedBox(height: 6), Text(r.ramble.equipmentNeeded!, style: c.bodyFont(15))],
        ],
      ),
    );

    final status = panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          statusPill(r, size: 13.5),
          const SizedBox(height: 12),
          Text(nextStepText(r), style: c.bodyFont(16)),
          if (r.actionNeeded) ...[
            const SizedBox(height: 16),
            r.canConfirm
                ? cta(r.pays ? 'Confirmer et payer ${cents(r.dueCents)}' : 'Confirmer qui vient', () => go(context, '/mes-reservations/${r.id}/$confirmPath'))
                : cta('Payer ${cents(r.dueCents)}', () => go(context, '/mes-reservations/${r.id}/paiement')),
          ],
          if (r.status == ResaStatus.pending || (r.status == ResaStatus.confirmed && !r.isPast)) ...[filetLine(), timeline(resaSteps(r), current: currentStep(r))],
        ],
      ),
    );

    final main = [
      status,
      const SizedBox(height: 36),
      Row(
        children: [
          Expanded(child: sectionLabel('Qui vient')),
          if (editable) Padding(padding: const EdgeInsets.only(bottom: 10), child: actionLink('+ Ajouter des participants', () {})),
        ],
      ),
      for (final (i, p) in r.participants.indexed) ...[
        if (i > 0) const Divider(height: 1, color: lineColor),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.name}${p.booker ? ' (vous)' : ''}', style: c.bodyFont(16)),
                    Text('${p.tariff} · ${euros(p.amount)}', style: c.bodyFont(13.5, color: muted)),
                    if (editable)
                      Wrap(
                        spacing: 16,
                        children: [
                          actionLink('Modifier', () {}, color: muted),
                          actionLink('Retirer', () {}, color: muted),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      if (r.pays) ...[
        const SizedBox(height: 32),
        sectionLabel('Paiement'),
        amountLine('Total', cents(r.totalCents)),
        if (r.voucherCents > 0) amountLine('Bons cadeaux', '−${cents(r.voucherCents)}'),
        if (r.paidCents > 0) amountLine('Payé par carte', cents(r.paidCents)),
        amountLine(r.paid ? 'Tout est payé' : 'Reste à payer', cents(r.dueCents), strong: true, color: r.paid ? Pdf.shadow : ink),
      ],
      if (r.status != ResaStatus.cancelled && !r.isPast) ...[
        const SizedBox(height: 36),
        tappable(
          Text(
            'Annuler la réservation',
            style: c.uiFont(14.5, color: darkRed).copyWith(decoration: TextDecoration.underline, decorationColor: darkRed),
          ),
          () {},
        ),
      ],
    ];

    return a2Page(context, [
      backTo('Mes réservations', () => go(context, '/mes-reservations')),
      if (!wide) ...[
        AspectRatio(
          aspectRatio: 16 / 10,
          child: cover(r.ramble, radius: BorderRadius.circular(20)),
        ),
        const SizedBox(height: 18),
      ],
      overline('Ma réservation'),
      const SizedBox(height: 8),
      tappable(Text(r.title, style: c.titleFont(wide ? 38 : 27, weight: FontWeight.w900)), () => context.go('/balades/${r.ramble.id}')),
      const SizedBox(height: 10),
      guidesLine(r.ramble, fullName: true),
      SizedBox(height: wide ? 32 : 22),
      twoColumns(
        context,
        main: main,
        aside: Column(
          children: [
            if (wide) ...[
              AspectRatio(
                aspectRatio: 16 / 10,
                child: cover(r.ramble, radius: BorderRadius.circular(20)),
              ),
              const SizedBox(height: 16),
            ],
            where,
          ],
        ),
      ),
    ]);
  }
}

// --- Confirmer : une page « Qui vient le … ? »

class ConfirmB extends StatefulWidget {
  const ConfirmB({super.key, required this.resa});
  final MockResa resa;
  @override
  State<ConfirmB> createState() => _ConfirmBState();
}

class _ConfirmBState extends State<ConfirmB> {
  final _away = <MockParticipant>{};

  @override
  Widget build(BuildContext context) {
    final r = widget.resa;
    final wide = isWide(context);
    final coming = r.participants.where((p) => !_away.contains(p)).toList();
    final total = coming.fold(0, (s, p) => s + (p.amount * 100).round());
    final button = cta(r.pays ? 'Confirmer et payer ${cents(total)}' : 'Confirmer', () {
      tunnel.update(() {
        r.participants.removeWhere(_away.contains);
        r.status = ResaStatus.confirmed;
      });
      go(context, r.pays ? '/mes-reservations/${r.id}/paiement' : '/mes-reservations/${r.id}');
    });
    final main = [
      for (final p in r.participants)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: checkLine('${p.name}${p.booker ? ' (vous)' : ''}', !_away.contains(p), () {
                  setState(() => _away.contains(p) ? _away.remove(p) : (coming.length > 1 ? _away.add(p) : null));
                }),
              ),
              Text(_away.contains(p) ? 'ne vient plus' : '${p.tariff} · ${euros(p.amount)}', style: c.bodyFont(14, color: _away.contains(p) ? darkRed : muted)),
            ],
          ),
        ),
      filetLine(),
      amountLine(r.pays ? 'À payer' : 'Total', cents(total), strong: true),
      const SizedBox(height: 20),
      if (!wide) ...[SizedBox(width: double.infinity, child: button), const SizedBox(height: 14)],
      note('Sans confirmation avant le ${dayMonth(r.deadline)} à ${hourText(r.deadline)}, la réservation est annulée et ses places libérées.'),
    ];
    return a2Page(context, [
      backTo('Ma réservation', () => go(context, '/mes-reservations/${r.id}')),
      pageTitle(
        context,
        'Confirmation',
        'Qui vient ${dayLongText(r.date).replaceFirst(RegExp(r'^\w+ '), 'le ')} ?',
        intro: 'Décochez ceux qui ne viennent plus${r.pays ? ' : vous ne payez que pour les présents' : ''}.',
      ),
      SizedBox(height: wide ? 32 : 20),
      twoColumns(
        context,
        main: main,
        aside: panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  thumb(r, width: 96, height: 72),
                  const SizedBox(width: 14),
                  Expanded(child: Text(r.title, style: c.titleFont(17))),
                ],
              ),
              const SizedBox(height: 12),
              Text(dateTimeText(r.date), style: c.bodyFont(15)),
              if (wide) ...[const SizedBox(height: 18), SizedBox(width: double.infinity, child: button)],
            ],
          ),
        ),
        asideFirst: false,
      ),
    ]);
  }
}

// --- Paiement : bon cadeau d'abord, récap façon ticket

Widget paymentRecap(MockResa r) => ticketBox(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline(dateTimeText(r.date)),
      const SizedBox(height: 6),
      Text(r.title, style: c.titleFont(18)),
      const SizedBox(height: 12),
      participantAmounts(r, size: 14.5),
      const Divider(height: 22, color: Pdf.yellow),
      amountLine('Total', cents(r.totalCents)),
      for (final v in r.vouchers) amountLine('Bon ••••-${v.code.length > 4 ? v.code.substring(v.code.length - 4) : v.code}', '−${cents(v.cents)}', color: Pdf.shadow),
      if (r.paidCents > 0) amountLine('Déjà payé', '−${cents(r.paidCents)}'),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(child: Text('Reste à payer', style: c.uiFont(16))),
          oval(cents(r.dueCents), width: 96),
        ],
      ),
    ],
  ),
);

class PaymentB extends StatelessWidget {
  const PaymentB({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final wide = isWide(context);
    void pay() {
      tunnel.update(() => r.paidCents += r.dueCents);
      go(context, '/mes-reservations/${r.id}/payee');
    }

    final main = [
      VoucherBox(resa: r, illustrated: true),
      const SizedBox(height: 28),
      if (r.dueCents > 0) ...[
        sectionLabel(r.vouchers.isEmpty ? 'Carte bancaire' : 'Le reste par carte'),
        fakeCard(),
        const SizedBox(height: 22),
        SizedBox(
          width: wide ? null : double.infinity,
          child: cta('Payer ${cents(r.dueCents)}', pay, icon: Icons.lock_outline),
        ),
        const SizedBox(height: 16),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            actionLink('Payer plus tard', () => go(context, '/mes-reservations/${r.id}')),
            Text('depuis votre réservation, même après la balade.', style: c.bodyFont(14, color: muted)),
          ],
        ),
      ] else ...[
        note('Vos bons cadeaux couvrent tout : votre réservation est payée.', kind: NoteKind.ok),
        const SizedBox(height: 18),
        greenButton('Terminer', () => go(context, '/mes-reservations/${r.id}/payee')),
      ],
    ];
    return a2Page(context, [
      backTo('Ma réservation', () => go(context, '/mes-reservations/${r.id}')),
      pageTitle(context, 'Paiement', 'Plus qu\'à payer'),
      SizedBox(height: wide ? 32 : 20),
      twoColumns(context, main: main, aside: paymentRecap(r), asideFirst: true),
    ]);
  }
}

class PaidB extends StatelessWidget {
  const PaidB({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final wide = isWide(context);
    return a2Page(context, maxWidth: 680, [
      Center(child: c.illustration(1, height: wide ? 190 : 150)),
      const SizedBox(height: 16),
      Center(
        child: Text(
          'Merci, c\'est payé !',
          textAlign: TextAlign.center,
          style: c.titleFont(wide ? 38 : 28, weight: FontWeight.w900),
        ),
      ),
      const SizedBox(height: 10),
      Center(
        child: Text(
          'Votre réservation est confirmée. Rendez-vous le ${dayMonth(r.date)} à ${hourText(r.date)}${r.meetingPoint.isEmpty ? '' : ', ${r.meetingPoint}'}. Le reçu part à ${r.email}.',
          textAlign: TextAlign.center,
          style: c.bodyFont(16, color: muted),
        ),
      ),
      const SizedBox(height: 28),
      paymentRecap(r),
      const SizedBox(height: 32),
      Wrap(
        spacing: 18,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [greenButton('Voir ma réservation', () => go(context, '/mes-reservations/${r.id}')), arrowLink('Offrir une balade à quelqu\'un', () => context.go('/bon-cadeau'))],
      ),
    ]);
  }
}
