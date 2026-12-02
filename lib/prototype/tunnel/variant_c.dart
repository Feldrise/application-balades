// PROTOTYPE — throwaway (branche proto/tunnel-reservation).
// C · Parcours retouché : les pages de B, mais le parcours change à deux endroits.
// - Réserver se fait en trois étapes (qui vient, vos coordonnées, vérifier), un écran court à la fois.
// - Confirmer et payer deviennent une seule page : qui vient, bon cadeau, carte, un seul bouton. Demande un changement
//   d'API : aujourd'hui le paiement n'est créé qu'une fois la réservation confirmée.
// Le reste (réservée, mes réservations, détail, paiement « plus tard », payée) est celui de B.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:balade/prototype/tunnel/tunnel_kit.dart';
import 'package:balade/prototype/tunnel/variant_b.dart';
import 'package:flutter/material.dart';

const _steps = ['Qui vient', 'Vos coordonnées', 'Vérifier'];

Widget _progress(int step) => Row(
  children: [
    for (final (i, s) in _steps.indexed) ...[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(color: i <= step ? Pdf.shadow : lineColor, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 6),
            Text(
              '${i + 1}. $s',
              style: c.uiFont(12.5, weight: FontWeight.w800, color: i == step ? Pdf.shadow : muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      if (i < _steps.length - 1) const SizedBox(width: 8),
    ],
  ],
);

class ReserveC extends StatelessWidget {
  const ReserveC({super.key, required this.r});
  final Ramble r;

  @override
  Widget build(BuildContext context) {
    final f = tunnel.formFor(r);
    return ListenableBuilder(
      listenable: f,
      builder: (context, _) {
        final wide = isWide(context);
        void next() {
          if (f.step == 0 && !f.namesValid) {
            f.update(() => f.showErrors = true);
            return;
          }
          if (f.step == 1) {
            f.update(() => f.showErrors = true);
            if (f.emailError != null) return;
          }
          if (f.step < 2) {
            f.update(() {
              f.step++;
              f.showErrors = false;
            });
          } else {
            submitForm(context, f);
          }
        }

        final content = switch (f.step) {
          0 => [...formCounters(f), const SizedBox(height: 32), ...formParticipants(context, f)],
          1 => formContact(f),
          _ => [
            sectionLabel('Votre réservation'),
            if (!wide) ...[rambleStrip(r), const SizedBox(height: 16)],
            for (final l in f.lines) amountLine('${l.first} ${l.last}${l.booker ? ' (vous)' : ''} · ${l.tariff}', l.amount == 0 ? 'gratuit' : euros(l.amount), size: 15),
            filetLine(),
            amountLine('Total estimé', cents(f.estimatedCents), strong: true),
            const SizedBox(height: 6),
            Text('Contact : ${f.email}${f.phone.trim().isEmpty ? '' : ' · ${f.phone}'}', style: c.bodyFont(14.5, color: muted)),
            const SizedBox(height: 8),
            actionLink('Modifier', () => f.update(() => f.step = 0)),
            const SizedBox(height: 28),
            if (f.waitingList) ...[note('Il n\'y a pas assez de places pour vous tous : toute la réservation passe en liste d\'attente.', kind: NoteKind.warn), const SizedBox(height: 24)],
            ...formHow(r),
          ],
        };
        final last = f.step == 2;
        final actions = Row(
          children: [
            if (f.step > 0) ...[outlineButton('Retour', () => f.update(() => f.step--)), const SizedBox(width: 12)],
            Expanded(child: last ? cta(f.waitingList ? 'Liste d\'attente' : 'Réserver', next) : greenButton('Continuer', next)),
          ],
        );
        final page = a2Page(context, [
          backTo(wide ? r.title : 'Retour à la balade', () => go(context, '/balades/${r.id}')),
          pageTitle(context, 'Réservation', _steps[f.step]),
          const SizedBox(height: 18),
          _progress(f.step),
          SizedBox(height: wide ? 32 : 24),
          wide
              ? twoColumns(context, main: [...content, const SizedBox(height: 28), actions], aside: recapAside(context, r, f))
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: content),
        ]);
        if (wide) return page;
        return Column(
          children: [
            Expanded(child: page),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: lineColor)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Total estimé · rien à payer aujourd\'hui', style: c.uiFont(12.5, color: muted)),
                      ),
                      Text(cents(f.estimatedCents), style: c.titleFont(18, weight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  actions,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Confirmer et payer, en une page.
class ConfirmPayC extends StatefulWidget {
  const ConfirmPayC({super.key, required this.resa});
  final MockResa resa;
  @override
  State<ConfirmPayC> createState() => _ConfirmPayCState();
}

class _ConfirmPayCState extends State<ConfirmPayC> {
  final _away = <MockParticipant>{};

  @override
  Widget build(BuildContext context) {
    final r = widget.resa;
    final wide = isWide(context);
    final coming = r.participants.where((p) => !_away.contains(p)).toList();
    final total = coming.fold(0, (s, p) => s + (p.amount * 100).round());
    final due = (total - r.voucherCents - r.paidCents).clamp(0, 1 << 30);
    void confirm() {
      tunnel.update(() {
        r.participants.removeWhere(_away.contains);
        r.status = ResaStatus.confirmed;
        if (r.pays) r.paidCents += r.dueCents;
      });
      go(context, r.pays ? '/mes-reservations/${r.id}/payee' : '/mes-reservations/${r.id}');
    }

    final main = [
      sectionLabel('1. Qui vient ?'),
      Text('Décochez ceux qui ne viennent plus${r.pays ? ' : vous ne payez que pour les présents' : ''}.', style: c.bodyFont(14.5, color: muted)),
      const SizedBox(height: 8),
      for (final p in r.participants)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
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
      if (r.pays) ...[
        const SizedBox(height: 30),
        sectionLabel('2. Un bon cadeau ?'),
        VoucherBox(resa: r, compact: true),
        if (due > 0) ...[const SizedBox(height: 30), sectionLabel('3. Carte bancaire'), fakeCard()],
      ],
      const SizedBox(height: 24),
      SizedBox(
        width: wide ? null : double.infinity,
        child: cta(r.pays ? (due > 0 ? 'Confirmer et payer ${cents(due)}' : 'Confirmer') : 'Confirmer', confirm, icon: r.pays && due > 0 ? Icons.lock_outline : null),
      ),
      const SizedBox(height: 14),
      note('Sans confirmation avant le ${dayMonth(r.deadline)} à ${hourText(r.deadline)}, la réservation est annulée et ses places libérées.'),
      const SizedBox(height: 14),
      Text('Prototype : cette page demande un changement d\'API (le paiement n\'existe aujourd\'hui qu\'après la confirmation).', style: c.bodyFont(12.5, color: muted)),
    ];
    final recap = ticketBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          overline(dateTimeText(r.date)),
          const SizedBox(height: 6),
          Text(r.title, style: c.titleFont(18)),
          const SizedBox(height: 12),
          for (final p in coming) amountLine(p.name, euros(p.amount), size: 14.5),
          const Divider(height: 22, color: Pdf.yellow),
          amountLine('Total', cents(total)),
          for (final v in r.vouchers) amountLine('Bon ••••-${v.code.length > 4 ? v.code.substring(v.code.length - 4) : v.code}', '−${cents(v.cents)}', color: Pdf.shadow),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text('À payer', style: c.uiFont(16))),
              oval(cents(due), width: 96),
            ],
          ),
        ],
      ),
    );
    return a2Page(context, [
      backTo('Ma réservation', () => go(context, '/mes-reservations/${r.id}')),
      pageTitle(context, 'Confirmation', r.pays ? 'Confirmer et payer' : 'Confirmer qui vient'),
      SizedBox(height: wide ? 32 : 20),
      twoColumns(context, main: main, aside: recap, asideFirst: true),
    ]);
  }
}
