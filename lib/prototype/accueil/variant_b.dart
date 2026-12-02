// PROTOTYPE — throwaway (branche proto/accueil-navigation).
// B · Agenda d'abord : l'accueil est le programme. Bandeau réduit, filtres, balades en agenda par mois, bon cadeau
// glissé dans la liste, puis une réassurance courte. Sur mobile, onglets en bas (Balades, Offrir, Réservations)
// et le compte (connexion, espace guide) derrière l'icône en haut.
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _filters = ['Toutes', 'Ce week-end', 'Rennes', 'Brocéliande', 'En famille'];

class HomeB extends StatefulWidget {
  const HomeB({super.key});

  @override
  State<HomeB> createState() => _HomeBState();
}

class _HomeBState extends State<HomeB> {
  String _filter = _filters.first;

  bool _keep(ProtoBalade b) => switch (_filter) {
    'Ce week-end' => b.weekend,
    'Rennes' || 'Brocéliande' => b.area == _filter,
    'En famille' => b.family,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final shown = protoBalades.where(_keep).toList();
    final rows = <Widget>[];
    String? month;
    for (final (i, b) in shown.indexed) {
      if (b.month != month) {
        month = b.month;
        rows.add(Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 20, bottom: 10), child: Text(b.month.toUpperCase(), style: c.uiFont(12, spacing: 0.8, color: muted))));
      }
      rows.add(Padding(padding: const EdgeInsets.only(bottom: 12), child: _AgendaRow(b)));
      if (i == 2) rows.add(Padding(padding: const EdgeInsets.only(bottom: 12, top: 4), child: _giftBanner(context)));
    }
    if (shown.length <= 2) rows.add(_giftBanner(context));

    return ListView(
      children: [
        hero(context, compact: true, photoHeight: 170),
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Centered(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Le programme', style: c.titleFont(wide ? 30 : 24)),
                const SizedBox(height: 6),
                filet(32),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final f in _filters)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: tappable(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                color: f == _filter ? Pdf.shadow : Colors.white,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: f == _filter ? Pdf.shadow : lineColor),
                              ),
                              child: Text(f, style: c.uiFont(14, color: f == _filter ? Colors.white : ink)),
                            ),
                            () => setState(() => _filter = f),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...rows,
              ],
            ),
            maxWidth: 820,
          ),
        ),
        Padding(padding: const EdgeInsets.only(top: 32), child: Centered(maxWidth: 820, child: _whyUs(context))),
        footer(context),
        const SizedBox(height: 150),
      ],
    );
  }

  Widget _giftBanner(BuildContext context) => tappable(
    Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
      decoration: BoxDecoration(color: const Color(0xfffff6d6), borderRadius: BorderRadius.circular(16), border: Border.all(color: Pdf.yellow, width: 2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pas de date qui convient ?', style: c.titleFont(18)),
                  const SizedBox(height: 4),
                  Text('Offrez un bon cadeau, valable 12 mois sur toutes nos balades.', style: c.bodyFont(14, color: muted)),
                  const SizedBox(height: 12),
                  c.ctaButton('Offrir une balade', icon: Icons.card_giftcard),
                ],
              ),
            ),
          ),
          c.illustration(2, height: 110),
        ],
      ),
    ),
    () => context.go('/bon-cadeau'),
  );

  Widget _whyUs(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: lineColor)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 56 + 2 * 36,
              height: 56,
              child: Stack(children: [for (final (i, g) in protoGuides.indexed) Positioned(left: i * 36.0, child: Container(decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white), padding: const EdgeInsets.all(2), child: guidePortrait(g, size: 52)))]),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Vera, Valentin et Val, guides naturalistes diplômés', style: c.uiFont(15, weight: FontWeight.w800))),
          ],
        ),
        const SizedBox(height: 16),
        for (final (title, sub) in protoGoodToKnow)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle, size: 18, color: Pdf.darkGreen),
                const SizedBox(width: 8),
                Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: '$title · ', style: c.uiFont(14.5)), TextSpan(text: sub, style: c.bodyFont(14, color: muted))]))),
              ],
            ),
          ),
        const SizedBox(height: 8),
        stars(),
        const SizedBox(height: 6),
        Text('« ${protoReviews.first.$2} »', style: c.bodyFont(14.5, style: FontStyle.italic)),
        const SizedBox(height: 4),
        Text('${protoReviews.first.$1} · avis Google', style: c.uiFont(13, color: muted)),
      ],
    ),
  );
}

class _AgendaRow extends StatelessWidget {
  const _AgendaRow(this.b);
  final ProtoBalade b;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x140b2a10), blurRadius: 12, offset: Offset(0, 4))]),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 58,
              color: const Color(0xffeef5ee),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(b.weekday, style: c.uiFont(12, color: muted)),
                  Text(b.day, style: c.uiFont(26, weight: FontWeight.w900, color: Pdf.shadow)),
                ],
              ),
            ),
            SizedBox(width: wide ? 180 : 84, child: photo(b.photo)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.title, style: c.titleFont(wide ? 18 : 15.5)),
                    const SizedBox(height: 4),
                    Text('${b.time.split(' · ').first} · ${b.place}', style: c.bodyFont(13, color: muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        guidePortrait(b.g, size: 22),
                        const SizedBox(width: 6),
                        Expanded(child: Text(b.g.firstName, style: c.uiFont(13, color: muted))),
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'dès ', style: c.bodyFont(12, color: muted)),
                          TextSpan(text: '${b.fromPrice} €', style: c.uiFont(16, weight: FontWeight.w900, color: Pdf.shadow)),
                        ])),
                      ],
                    ),
                    if (b.full || b.remaining <= 3) ...[
                      const SizedBox(height: 8),
                      c.badge(b.full ? 'Complet · liste d\'attente' : 'Plus que ${b.remaining} places', b.full ? BadgeKind.full : BadgeKind.few),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre haute B : logo et compte ; sur desktop les trois entrées en onglets.
class NavB extends ConsumerWidget {
  const NavB({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = isWide(context);
    return topBarFrame(
      height: wide ? 72 : 60,
      child: Centered(
        maxWidth: 1200,
        padding: wide ? 32 : 8,
        child: Row(
          children: [
            const SizedBox(width: 8),
            tappable(pdfLogoImage(height: wide ? 38 : 32), () => context.go('/')),
            if (wide) ...[
              const SizedBox(width: 28),
              desktopLink(context, const NavEntry('Balades', '/', Icons.nature_people_outlined), path == '/' || path.startsWith('/balades') ? '/' : path),
              desktopLink(context, navGift, path),
              desktopLink(context, navReservations, path),
            ],
            const Spacer(),
            _AccountMenu(wide: wide),
          ],
        ),
      ),
    );
  }
}

class _AccountMenu extends ConsumerWidget {
  const _AccountMenu({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = isSignedIn(ref);
    return PopupMenuButton<String>(
      tooltip: 'Compte',
      position: PopupMenuPosition.under,
      color: Colors.white,
      onSelected: (v) async {
        if (v == 'logout') {
          await signOut(ref);
        } else if (context.mounted) {
          context.go(v);
        }
      },
      itemBuilder: (_) => [
        if (!signedIn) PopupMenuItem(value: '/connexion', child: Text('Se connecter', style: c.uiFont(15))),
        PopupMenuItem(value: '/admin', child: Text(signedIn && canManage(ref) ? managementLabel(ref) : 'Vous êtes guide ? Espace guide', style: c.uiFont(15, color: Pdf.shadow))),
        PopupMenuItem(value: '/bon-cadeau/solde', child: Text('Solde d\'un bon cadeau', style: c.uiFont(15))),
        if (signedIn) PopupMenuItem(value: 'logout', child: Text('Se déconnecter', style: c.uiFont(15, color: muted))),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(signedIn ? Icons.account_circle : Icons.account_circle_outlined, color: ink, size: 28),
            if (wide) ...[const SizedBox(width: 6), Text(signedIn ? 'Mon compte' : 'Se connecter', style: c.uiFont(14))],
          ],
        ),
      ),
    );
  }
}

/// Onglets du bas B, mobile seulement.
class BottomTabsB extends StatelessWidget {
  const BottomTabsB({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, IconData icon, String route, bool on, {bool gift = false}) => Expanded(
      child: InkWell(
        onTap: () => context.go(route),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              decoration: BoxDecoration(color: on ? (gift ? Pdf.yellow : const Color(0xffe2f5e4)) : (gift ? const Color(0xfffff6d6) : null), borderRadius: BorderRadius.circular(99)),
              child: Icon(icon, color: on ? Pdf.shadow : ink, size: 24),
            ),
            const SizedBox(height: 4),
            Text(label, style: c.uiFont(12, color: on ? Pdf.shadow : ink)),
          ],
        ),
      ),
    );
    return Container(
      height: 68,
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: lineColor))),
      child: Row(
        children: [
          tab('Balades', Icons.nature_people_outlined, '/', path == '/' || path.startsWith('/balades')),
          tab('Offrir', Icons.card_giftcard, '/bon-cadeau', path.startsWith('/bon-cadeau'), gift: true),
          tab('Réservations', Icons.calendar_today_outlined, '/mes-reservations', path.startsWith('/mes-reservations')),
        ],
      ),
    );
  }
}
