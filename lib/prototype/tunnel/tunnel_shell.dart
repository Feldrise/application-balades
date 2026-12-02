// PROTOTYPE — throwaway (branche proto/tunnel-reservation).
// Trois variantes du tunnel de réservation, à choisir avec ?tunnel=A|B|C ou la barre flottante (← →), sur les vraies
// routes : /balades/:id/reserver, /mes-reservations, /mes-reservations/:id, …/confirmer, …/paiement, et deux routes du
// prototype pour les écrans de succès (…/reservee, …/payee). Le menu « Écran » saute à chaque étape. Tout est factice :
// pas de connexion, rien n'est envoyé à l'API.
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/catalogue/catalogue_shell.dart';
import 'package:balade/prototype/charte/prototype_switcher.dart';
import 'package:balade/prototype/tunnel/tunnel_data.dart';
import 'package:balade/prototype/tunnel/tunnel_kit.dart';
import 'package:balade/prototype/tunnel/variant_a.dart';
import 'package:balade/prototype/tunnel/variant_b.dart';
import 'package:balade/prototype/tunnel/variant_c.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

const _labels = ['A · Habillage seul', 'B · Pages A2, même parcours', 'C · Parcours retouché'];
const _pitches = [
  'Les écrans actuels à l\'identique (feuilles, boîtes de dialogue, cartes), seulement aux couleurs, polices et boutons A2.',
  'Même parcours, même API : chaque étape devient une page A2, la balade reste visible, « la suite » est datée, la liste est triée par ce qui reste à faire.',
  'B, plus deux changements de parcours : réserver en 3 étapes, confirmer et payer sur une seule page (change l\'API).',
];

Widget _keyed(Widget child) => KeyedSubtree(key: ValueKey(tunnelVariant.value), child: child);

Widget _withResa(int? id, Widget Function(BuildContext, MockResa) builder) => TunnelLoaded(
  builder: (context) {
    final r = id == null ? null : tunnel.byId(id);
    return r == null ? missing(context) : _keyed(builder(context, r));
  },
);

class ProtoReserve extends StatelessWidget {
  const ProtoReserve({super.key, required this.id, required this.state});
  final int id;
  final GoRouterState state;
  @override
  Widget build(BuildContext context) {
    syncTunnel(state);
    return TunnelLoaded(
      builder: (context) {
        final r = tunnel.rambleById(id);
        if (r == null) return Center(child: Text('Balade introuvable.', style: c.bodyFont(16)));
        return _keyed(switch (tunnelVariant.value) {
          0 => ReservationSheetA(
            r: r,
            backdrop: ProtoFiche(id: id, state: state),
          ),
          1 => ReserveB(r: r),
          _ => ReserveC(r: r),
        });
      },
    );
  }
}

class ProtoReservations extends StatelessWidget {
  const ProtoReservations({super.key, required this.state});
  final GoRouterState state;
  @override
  Widget build(BuildContext context) {
    syncTunnel(state);
    return TunnelLoaded(builder: (context) => _keyed(tunnelVariant.value == 0 ? const ReservationsA() : const ReservationsB()));
  }
}

class ProtoResaPage extends StatelessWidget {
  const ProtoResaPage({super.key, required this.id, required this.state, required this.screen});
  final int? id;
  final GoRouterState state;

  /// '', 'reservee', 'confirmer', 'paiement', 'payee'
  final String screen;

  @override
  Widget build(BuildContext context) {
    syncTunnel(state);
    return _withResa(id, (context, r) {
      final v = tunnelVariant.value;
      return switch (screen) {
        'reservee' =>
          v == 0
              ? BookedDialogA(
                  resa: r,
                  backdrop: ProtoFiche(id: r.ramble.id, state: state),
                )
              : BookedB(resa: r),
        'confirmer' => switch (v) {
          0 => ConfirmSheetA(resa: r),
          1 => ConfirmB(resa: r),
          _ => ConfirmPayC(resa: r),
        },
        'paiement' => v == 0 ? PaymentA(resa: r) : PaymentB(resa: r),
        'payee' => v == 0 ? PaidDialogA(resa: r) : PaidB(resa: r),
        _ => v == 0 ? ReservationA(resa: r) : ReservationB(resa: r),
      };
    });
  }
}

/// Les étapes du tunnel, pour le menu « Écran ».
List<(String, String)> tunnelScreens() {
  final m = tunnel.main?.id ?? 0;
  return [
    ('Fiche balade', '/balades/$m'),
    ('1 · Réserver', '/balades/$m/reserver'),
    ('2 · Réservée', '/mes-reservations/100/reservee'),
    ('3 · Mes réservations', '/mes-reservations'),
    ('4 · Ma réservation, à confirmer', '/mes-reservations/101'),
    ('5 · Confirmer', '/mes-reservations/101/confirmer'),
    ('6 · Paiement (bon cadeau)', '/mes-reservations/103/paiement'),
    ('7 · Payée', '/mes-reservations/103/payee'),
    ('Ma réservation, liste d\'attente', '/mes-reservations/104'),
    ('Ma réservation, passée et payée', '/mes-reservations/105'),
  ];
}

bool isTunnelPath(String path) => path.startsWith('/mes-reservations') || RegExp(r'^/balades/\d+(/reserver)?$').hasMatch(path);

/// Pages du tunnel qui ont une barre fixe en bas sur mobile : le sélecteur remonte au-dessus.
bool tunnelHasBottomBar(String path) {
  if (RegExp(r'^/balades/\d+$').hasMatch(path)) return true;
  if (path.endsWith('/reserver')) return true;
  return tunnelVariant.value == 0 && (path.endsWith('/paiement') || path.endsWith('/confirmer'));
}

class TunnelSwitcher extends StatelessWidget {
  const TunnelSwitcher({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([tunnelVariant, tunnel]),
    builder: (context, _) {
      final i = tunnelVariant.value;
      final screens = tunnelScreens();
      final current = screens.where((s) => s.$2 == path).firstOrNull?.$1 ?? path;
      final style = GoogleFonts.robotoMono(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xff111827),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: const Color(0xfff472b6), width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PopupMenuButton<String>(
                  tooltip: 'Aller à une étape',
                  onSelected: (p) => context.go(t(p)),
                  itemBuilder: (context) => [
                    for (final (label, p) in screens)
                      PopupMenuItem(
                        value: p,
                        child: Text(label, style: GoogleFonts.robotoMono(fontSize: 13)),
                      ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                    child: Text('Écran : $current ▾', style: style),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    tunnel.reset();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prototype : réservations factices remises à zéro.')));
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                    child: Text('↺', style: style.copyWith(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          PrototypeSwitcher(
            labels: _labels,
            current: i,
            caption: isWide(context) ? _pitches[i] : null,
            onChanged: (n) {
              tunnelVariant.value = n;
              context.go('$path?tunnel=${tunnelKeys[n]}');
            },
          ),
        ],
      );
    },
  );
}
