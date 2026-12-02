// PROTOTYPE — throwaway (branche proto/tunnel-reservation).
// A · Habillage seul : les écrans actuels, à l'identique (feuille de réservation, boîte « Réservation enregistrée »,
// liste de cartes, détail en cartes, feuille de confirmation, page de paiement, boîte « Paiement réussi »), avec
// seulement les couleurs, les polices, les champs et les boutons de la charte A2, et la navigation A2 au lieu de
// l'en-tête vert. Le bouton d'appel jaune sert à « Réserver », « Confirmer et payer » et « Payer ».
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:balade/prototype/tunnel/tunnel_kit.dart';
import 'package:flutter/material.dart';

Widget _card({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) => Container(
  width: double.infinity,
  padding: padding,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: lineColor),
  ),
  child: child,
);

Widget _cardTitle(String text, {IconData? icon}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Row(
    children: [
      if (icon != null) ...[Icon(icon, size: 20, color: Pdf.darkGreen), const SizedBox(width: 8)],
      Text(text, style: c.titleFont(17)),
    ],
  ),
);

Widget _narrow(BuildContext context, List<Widget> children) => a2Page(context, children, maxWidth: 720);

// --- Réserver : la feuille, par-dessus la fiche

class ReservationSheetA extends StatelessWidget {
  const ReservationSheetA({super.key, required this.r, required this.backdrop});
  final Ramble r;
  final Widget backdrop;

  @override
  Widget build(BuildContext context) {
    final f = tunnel.formFor(r);
    return sheetOver(
      context,
      backdrop: backdrop,
      onClose: () => go(context, '/balades/${r.id}'),
      sheet: ListenableBuilder(
        listenable: f,
        builder: (context, _) => Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.event_available, color: Pdf.darkGreen, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Réserver', style: c.titleFont(24, weight: FontWeight.w900)),
                        Text(r.title, style: c.bodyFont(15, color: muted)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => go(context, '/balades/${r.id}'),
                    icon: const Icon(Icons.close, color: ink),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Text('Combien de personnes ?', style: c.titleFont(17)),
                  const SizedBox(height: 4),
                  ...counters(f),
                  const SizedBox(height: 20),
                  Text('Participants', style: c.titleFont(17)),
                  const SizedBox(height: 10),
                  for (final (i, l) in f.lines.indexed) ...[
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text('Participant ${i + 1}', style: c.uiFont(14.5))),
                              if (f.total > 1)
                                IconButton(
                                  onPressed: () => f.update(() => f.lines.removeAt(i)),
                                  icon: const Icon(Icons.close, size: 20, color: muted),
                                  tooltip: 'Retirer',
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: NameField(
                                  key: ValueKey('a-f-${identityHashCode(l)}'),
                                  label: 'Prénom *',
                                  value: l.first,
                                  error: f.lineError(l, 'first'),
                                  onChanged: (v) => f.update(() => l.first = v),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: NameField(
                                  key: ValueKey('a-l-${identityHashCode(l)}'),
                                  label: 'Nom *',
                                  value: l.last,
                                  error: f.lineError(l, 'last'),
                                  onChanged: (v) => f.update(() => l.last = v),
                                ),
                              ),
                            ],
                          ),
                          if (f.hasTariffChoice) ...[const SizedBox(height: 10), tariffChips(f, i)],
                          const SizedBox(height: 10),
                          checkLine('C\'est moi qui réserve', l.booker, () => f.setBooker(i, !l.booker)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 8),
                  Text('Contact', style: c.titleFont(17)),
                  const SizedBox(height: 4),
                  Text(
                    'La personne qui réserve est le contact : elle reçoit les emails et gère la réservation. Les autres participants n\'ont pas besoin d\'email.',
                    style: c.bodyFont(14, color: muted),
                  ),
                  const SizedBox(height: 12),
                  NameField(label: 'Email *', value: f.email, keyboard: TextInputType.emailAddress, error: f.emailError, onChanged: (v) => f.update(() => f.email = v)),
                  const SizedBox(height: 12),
                  NameField(label: 'Téléphone (facultatif)', value: f.phone, keyboard: TextInputType.phone, onChanged: (v) => f.update(() => f.phone = v)),
                  const SizedBox(height: 20),
                  if (f.waitingList) ...[
                    note(
                      'Il n\'y a pas assez de places pour tous les participants : toute la réservation sera placée en liste d\'attente et passera en entier dès que la place le permettra.',
                      kind: NoteKind.warn,
                    ),
                    const SizedBox(height: 10),
                  ],
                  note('Vous ne payez pas maintenant : la confirmation et le paiement ont lieu 3 jours avant la balade.'),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: lineColor)),
              ),
              child: Column(
                children: [
                  amountLine('Montant estimé', cents(f.estimatedCents), strong: true),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: cta('Réserver pour ${people(f.total)}', () {
                      if (!f.valid) {
                        f.update(() => f.showErrors = true);
                        return;
                      }
                      final created = tunnel.submit(f);
                      go(context, '/mes-reservations/${created.id}/reservee');
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Réservation enregistrée : la boîte de dialogue

class BookedDialogA extends StatelessWidget {
  const BookedDialogA({super.key, required this.resa, required this.backdrop});
  final MockResa resa;
  final Widget backdrop;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final waiting = r.status == ResaStatus.waitingList;
    return dialogOver(
      backdrop: backdrop,
      dialog: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Icon(Icons.check_circle, color: Pdf.darkGreen, size: 48)),
            const SizedBox(height: 12),
            Center(
              child: Text(
                waiting ? 'Réservation en liste d\'attente' : 'Réservation enregistrée !',
                textAlign: TextAlign.center,
                style: c.titleFont(22, weight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 16),
            Text(r.title, style: c.titleFont(17)),
            const SizedBox(height: 12),
            Text('Participants', style: c.uiFont(14)),
            const SizedBox(height: 4),
            for (final p in r.participants) amountLine(p.name, p.tariff, size: 14.5),
            filetLine(),
            amountLine('Montant estimé', cents(r.totalCents), strong: true),
            const SizedBox(height: 12),
            note(switch (r.status) {
              ResaStatus.waitingList => 'Toute votre réservation est en liste d\'attente : elle passera en entier dès que la place le permettra.',
              ResaStatus.confirmed => 'La balade a lieu dans moins de 3 jours : votre réservation est déjà confirmée.',
              _ => 'Vous ne payez pas maintenant : la confirmation et le paiement ont lieu 3 jours avant la balade.',
            }, kind: waiting ? NoteKind.warn : NoteKind.info),
            const SizedBox(height: 10),
            Text('Un récapitulatif a été envoyé à ${r.email}.', style: c.bodyFont(13.5, color: muted)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => go(context, '/balades/${r.ramble.id}'),
                  child: Text('Fermer', style: c.uiFont(15, color: Pdf.shadow)),
                ),
                const SizedBox(width: 8),
                greenButton('Voir mes réservations', () => go(context, '/mes-reservations')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- Mes réservations : la liste de cartes

class ReservationsA extends StatelessWidget {
  const ReservationsA({super.key});

  @override
  Widget build(BuildContext context) {
    final resas = tunnel.resas!;
    return _narrow(context, [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: pageTitle(context, 'Votre espace', 'Mes réservations')),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.refresh, color: Pdf.shadow),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      const SizedBox(height: 20),
      for (final r in resas) ...[
        tappable(
          _card(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateBlock(r.date),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: c.titleFont(17)),
                      Text('${hourText(r.date)}${r.place.isEmpty ? '' : ' · ${r.place}'}', style: c.bodyFont(14, color: muted)),
                      const SizedBox(height: 6),
                      statusPill(r),
                      const SizedBox(height: 6),
                      Text('${participantsText(r.participants.length)} · ${cents(r.totalCents)}', style: c.bodyFont(14.5)),
                      if (r.status == ResaStatus.pending) ...[
                        const SizedBox(height: 4),
                        Text(
                          'À confirmer entre le ${dayMonth(r.opening)} et le ${dayMonth(r.deadline)} à ${hourText(r.deadline)}',
                          style: c.uiFont(13.5, weight: FontWeight.w800, color: const Color(0xff6b5200)),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted),
              ],
            ),
          ),
          () => go(context, '/mes-reservations/${r.id}'),
        ),
        const SizedBox(height: 10),
      ],
    ]);
  }
}

// --- Ma réservation : le détail en cartes

class ReservationA extends StatelessWidget {
  const ReservationA({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    final guides = r.ramble.guides;
    return _narrow(context, [
      backTo('Mes réservations', () => go(context, '/mes-reservations')),
      pageTitle(context, 'Votre espace', 'Ma réservation'),
      const SizedBox(height: 20),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateBlock(r.date),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title, style: c.titleFont(20)),
                      Text(dateTimeText(r.date), style: c.bodyFont(15)),
                      const SizedBox(height: 6),
                      statusPill(r),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(nextStepText(r), style: c.bodyFont(15)),
            if (r.canConfirm) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: cta(
                  r.pays ? 'Confirmer et payer' : 'Confirmer ma réservation',
                  () => go(context, '/mes-reservations/${r.id}/confirmer'),
                  icon: r.pays ? Icons.credit_card : Icons.event_available,
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle('Rendez-vous', icon: Icons.place_outlined),
            Text(r.meetingPoint.isEmpty ? 'Lieu communiqué par le guide' : r.meetingPoint, style: c.bodyFont(15)),
            const SizedBox(height: 10),
            outlineButton('Ouvrir dans Maps', () {}, icon: Icons.map_outlined),
          ],
        ),
      ),
      if (guides.isNotEmpty) ...[
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardTitle(guides.length > 1 ? 'Vos guides' : 'Votre guide', icon: Icons.person_outline),
              for (final g in guides)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      guideAvatar(g, size: 36),
                      const SizedBox(width: 10),
                      Text(guideName(g), style: c.uiFont(15)),
                    ],
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  outlineButton('Appeler', () {}, icon: Icons.phone_outlined),
                  outlineButton('Écrire', () {}, icon: Icons.mail_outline),
                ],
              ),
            ],
          ),
        ),
      ],
      if ((r.ramble.equipmentNeeded ?? '').isNotEmpty) ...[
        const SizedBox(height: 12),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardTitle('À prévoir', icon: Icons.backpack_outlined),
              Text(r.ramble.equipmentNeeded!, style: c.bodyFont(15)),
            ],
          ),
        ),
      ],
      const SizedBox(height: 12),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle(r.participants.length > 1 ? 'Participants (${r.participants.length})' : 'Participant', icon: Icons.group_outlined),
            for (final p in r.participants)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text('${p.name}${p.booker ? ' (vous)' : ''}', style: c.bodyFont(15))),
                    Text('${p.tariff} · ${euros(p.amount)}', style: c.bodyFont(14, color: muted)),
                    if (r.status != ResaStatus.cancelled && !r.paid) ...[
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.edit_outlined, size: 18, color: Pdf.shadow),
                        tooltip: 'Modifier',
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.person_remove_outlined, size: 18, color: darkRed),
                        tooltip: 'Retirer',
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle('Paiement', icon: Icons.euro),
            amountLine('Montant', cents(r.totalCents)),
            if (r.voucherCents > 0) amountLine('Bons cadeaux', '−${cents(r.voucherCents)}'),
            if (r.paidCents > 0) amountLine('Payé par carte', cents(r.paidCents)),
            if (r.toPay) amountLine('Reste à payer', cents(r.dueCents), strong: true),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (r.toPay) ...[
        SizedBox(
          width: double.infinity,
          child: cta('Payer ${cents(r.dueCents)}', () => go(context, '/mes-reservations/${r.id}/paiement'), icon: Icons.credit_card),
        ),
        const SizedBox(height: 10),
      ],
      if (r.status != ResaStatus.cancelled && !r.isPast) ...[
        SizedBox(
          width: double.infinity,
          child: outlineButton('Ajouter des participants', () {}, icon: Icons.group_add_outlined),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.cancel_outlined, color: darkRed),
            label: Text('Annuler la réservation', style: c.uiFont(15, color: darkRed)),
          ),
        ),
      ],
    ]);
  }
}

// --- Confirmer : la feuille, par-dessus le détail

class ConfirmSheetA extends StatelessWidget {
  const ConfirmSheetA({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    return sheetOver(
      context,
      backdrop: ReservationA(resa: r),
      onClose: () => go(context, '/mes-reservations/${r.id}'),
      sheet: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(2)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_available, color: Pdf.darkGreen, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Confirmer ma réservation', style: c.titleFont(22, weight: FontWeight.w900)),
                    ),
                    IconButton(
                      onPressed: () => go(context, '/mes-reservations/${r.id}'),
                      icon: const Icon(Icons.close, color: ink),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Vérifiez qui vient : retirez les participants qui ne viennent plus avant de confirmer${r.pays ? ', pour ne payer que pour les présents' : ''}.',
                  style: c.bodyFont(15, color: muted),
                ),
                const SizedBox(height: 12),
                for (final p in r.participants)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${p.name}${p.booker ? ' (vous)' : ''}', style: c.bodyFont(15.5)),
                    subtitle: Text('${p.tariff} · ${euros(p.amount)}', style: c.bodyFont(13.5, color: muted)),
                    trailing: r.participants.length > 1
                        ? IconButton(
                            onPressed: () => tunnel.update(() => r.participants.remove(p)),
                            icon: const Icon(Icons.person_remove_outlined, color: darkRed),
                            tooltip: 'Ne vient plus',
                          )
                        : null,
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: lineColor)),
            ),
            child: Column(
              children: [
                amountLine('Montant', cents(r.totalCents), strong: true),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: cta(r.pays ? 'Confirmer et payer ${cents(r.dueCents)}' : 'Confirmer', () {
                    tunnel.update(() => r.status = ResaStatus.confirmed);
                    go(context, r.pays ? '/mes-reservations/${r.id}/paiement' : '/mes-reservations/${r.id}');
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Paiement : la page actuelle

class PaymentA extends StatelessWidget {
  const PaymentA({super.key, required this.resa});
  final MockResa resa;

  @override
  Widget build(BuildContext context) {
    final r = resa;
    return Column(
      children: [
        Expanded(
          child: _narrow(context, [
            backTo('Ma réservation', () => go(context, '/mes-reservations/${r.id}')),
            pageTitle(context, 'Paiement', r.title),
            const SizedBox(height: 20),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('Participants (${r.participants.length})'),
                  for (final p in r.participants) amountLine(p.name, '${p.tariff} · ${euros(p.amount)}', size: 14.5),
                  filetLine(),
                  amountLine('Total', cents(r.totalCents)),
                  if (r.paidCents > 0) amountLine('Déjà payé', cents(r.paidCents)),
                  if (r.voucherCents > 0) amountLine('Bons cadeaux', '−${cents(r.voucherCents)}'),
                  amountLine('À payer maintenant', cents(r.dueCents), strong: true, color: Pdf.shadow),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(child: VoucherBox(resa: r)),
            if (r.dueCents > 0) ...[
              const SizedBox(height: 12),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardTitle('Carte bancaire', icon: Icons.credit_card),
                    fakeCard(),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              note('Votre réservation est payée : vos bons cadeaux couvrent tout, il n\'y a rien à payer par carte.', kind: NoteKind.ok),
            ],
          ]),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: lineColor)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: r.dueCents == 0
                  ? SizedBox(width: double.infinity, child: greenButton('Voir ma réservation', () => go(context, '/mes-reservations/${r.id}')))
                  : Row(
                      children: [
                        Expanded(child: outlineButton('Plus tard', () => go(context, '/mes-reservations/${r.id}'))),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: cta('Payer ${cents(r.dueCents)}', () {
                            tunnel.update(() => r.paidCents += r.dueCents);
                            go(context, '/mes-reservations/${r.id}/payee');
                          }),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class PaidDialogA extends StatelessWidget {
  const PaidDialogA({super.key, required this.resa});
  final MockResa resa;
  @override
  Widget build(BuildContext context) => dialogOver(
    backdrop: PaymentA(resa: resa),
    dialog: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Pdf.darkGreen, size: 48),
          const SizedBox(height: 12),
          Text('Paiement réussi !', style: c.titleFont(22, weight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text('Votre réservation est confirmée et payée.', style: c.bodyFont(15.5)),
          const SizedBox(height: 20),
          Align(alignment: Alignment.centerRight, child: greenButton('Voir ma réservation', () => go(context, '/mes-reservations/${resa.id}'))),
        ],
      ),
    ),
  );
}
