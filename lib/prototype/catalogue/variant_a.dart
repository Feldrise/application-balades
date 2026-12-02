// PROTOTYPE — throwaway (branche proto/catalogue-fiche).
// A · Programme : le catalogue est un agenda, une ligne par date, groupé par mois, sans cartes (listes à filets).
// Fiche classique : grande photo, contenu en colonne, encart de réservation collant à droite sur desktop,
// barre de réservation fixe en bas sur mobile.
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/accueil/variant_a2.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:balade/prototype/catalogue/catalogue_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CatalogueA extends StatelessWidget {
  const CatalogueA({super.key, required this.all});
  final List<Ramble> all;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: catalogueFilters,
    builder: (context, f, _) {
      final wide = isWide(context);
      final shown = all.where(f.matches).toList();
      final byMonth = <String, List<Ramble>>{};
      for (final r in shown) {
        byMonth.putIfAbsent(monthOf(r), () => []).add(r);
      }
      return ListView(
        padding: EdgeInsets.only(top: wide ? 56 : 32, bottom: 120),
        children: [
          Grid(child: catalogueIntro(context)),
          SizedBox(height: wide ? 36 : 24),
          Grid(child: wide ? Row(children: [const SizedBox(width: 380, child: SearchBox()), const SizedBox(width: 16), Expanded(child: filterRow(context, all, f))]) : const SearchBox()),
          if (!wide) ...[const SizedBox(height: 12), filterRow(context, all, f)],
          const SizedBox(height: 18),
          Grid(child: resultsLine(shown, f)),
          if (shown.isEmpty) Grid(child: emptyResults(context)),
          for (final MapEntry(key: month, value: list) in byMonth.entries) ...[
            SizedBox(height: wide ? 48 : 32),
            Grid(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(month, style: c.titleFont(wide ? 28 : 22)),
                  const SizedBox(width: 12),
                  Padding(padding: const EdgeInsets.only(bottom: 3), child: Text('${list.length} date${list.length > 1 ? 's' : ''}', style: c.uiFont(13.5, color: muted))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Grid(
              child: Column(
                children: [
                  for (final r in list) ...[const Divider(color: lineColor, height: 1), _Row(r)],
                ],
              ),
            ),
          ],
          const Padding(padding: EdgeInsets.only(top: 100), child: SiteFooter()),
        ],
      );
    },
  );
}

class _Row extends StatelessWidget {
  const _Row(this.r);
  final Ramble r;

  Widget _dateBlock(bool wide) => SizedBox(
    width: wide ? 72 : 50,
    child: Column(
      children: [
        Text(weekdayAbbr(r).toUpperCase(), style: c.uiFont(wide ? 13 : 11.5, weight: FontWeight.w800, color: muted, spacing: 1)),
        Text(dayNumber(r), style: c.titleFont(wide ? 38 : 30, weight: FontWeight.w900, color: Pdf.shadow).copyWith(height: 1.05)),
        Text(hourOf(r), style: c.uiFont(wide ? 14 : 12.5, color: ink)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final open = () => context.go('/balades/${r.id}');
    if (!wide) {
      return tappable(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dateBlock(false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: c.titleFont(17)),
                    const SizedBox(height: 4),
                    Text('${areaOf(r)} · ${r.location} · ${duration(r)}', style: c.bodyFont(13.5, color: muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    guidesLine(r, size: 24, fontSize: 13.5),
                    const SizedBox(height: 10),
                    Row(children: [priceFrom(r, size: 17), const SizedBox(width: 10), Flexible(child: placesBadge(r))]),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(width: 84, height: 96, child: cover(r, radius: BorderRadius.circular(12))),
            ],
          ),
        ),
        open,
      );
    }
    return tappable(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            _dateBlock(true),
            const SizedBox(width: 24),
            SizedBox(width: 180, height: 120, child: cover(r, radius: BorderRadius.circular(14))),
            const SizedBox(width: 28),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  overline('${areaOf(r)} · ${duration(r)}'),
                  const SizedBox(height: 6),
                  Text(r.title, style: c.titleFont(22)),
                  const SizedBox(height: 6),
                  Text(r.location ?? '', style: c.bodyFont(15, color: muted)),
                  const SizedBox(height: 10),
                  guidesLine(r),
                ],
              ),
            ),
            const SizedBox(width: 24),
            SizedBox(
              width: 220,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  priceFrom(r, size: 22),
                  const SizedBox(height: 10),
                  placesBadge(r),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.chevron_right, color: Pdf.shadow, size: 28),
          ],
        ),
      ),
      open,
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------

class FicheA extends StatelessWidget {
  const FicheA({super.key, required this.r});
  final Ramble r;

  Widget _head(BuildContext context, bool wide) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      overline('${areaOf(r)} · ${rambleTypeLabel(r)}'),
      const SizedBox(height: 10),
      Text(r.title, style: c.titleFont(wide ? 40 : 28, weight: FontWeight.w900)),
      const SizedBox(height: 14),
      metaLine(Icons.event, '${dayLong(r)} à ${hourOf(r)}', size: 16),
      metaLine(Icons.schedule, 'Durée : ${duration(r)}', size: 16),
      metaLine(Icons.place_outlined, r.location ?? '', size: 16),
      const SizedBox(height: 10),
      guidesLine(r, size: 36, fontSize: 16, fullName: true),
    ],
  );

  Widget _body(BuildContext context, bool wide) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (r.description?.isNotEmpty == true) ...[
        subHeading('La balade', 'Ce que vous allez découvrir'),
        const SizedBox(height: 12),
        Text(r.description!, style: c.bodyFont(wide ? 17 : 16).copyWith(height: 1.65)),
        const SizedBox(height: 40),
      ],
      subHeading('Infos pratiques', 'Avant de partir'),
      const SizedBox(height: 6),
      practicalInfo(r),
      const SizedBox(height: 40),
      subHeading(r.guides.length > 1 ? 'Vos guides' : 'Votre guide', 'Qui vous accompagne'),
      const SizedBox(height: 18),
      for (final g in r.guides) Padding(padding: const EdgeInsets.only(bottom: 24), child: guideBlock(context, g, wide: wide)),
    ],
  );

  Widget _bookingCard(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 8))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dayLong(r), style: c.titleFont(20)),
                  const SizedBox(height: 4),
                  Text('${hourOf(r)} · ${duration(r)}', style: c.bodyFont(15, color: muted)),
                ],
              ),
            ),
            ovalFrom(r, width: 96),
          ],
        ),
        const SizedBox(height: 14),
        placesBadge(r),
        const SizedBox(height: 14),
        pricesList(r, size: 15),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: Center(child: reserveCta(context, r))),
        const SizedBox(height: 12),
        Text('Vous confirmerez 3 jours avant la balade, et paierez à ce moment-là.', style: c.bodyFont(13, color: muted), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        const Divider(color: lineColor, height: 1),
        const SizedBox(height: 14),
        Center(child: offerLink(context)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    if (!wide) {
      return Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AspectRatio(aspectRatio: 4 / 3, child: cover(r)),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: tappable(
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back, color: Pdf.shadow, size: 22),
                        ),
                        () => context.go('/balades'),
                      ),
                    ),
                    Positioned(right: 16, bottom: -30, child: ovalFrom(r, width: 100)),
                  ],
                ),
                const SizedBox(height: 22),
                Grid(child: _head(context, false)),
                const SizedBox(height: 18),
                Grid(child: Align(alignment: Alignment.centerLeft, child: placesBadge(r))),
                const SizedBox(height: 26),
                Grid(child: subHeading('Tarifs', 'Par participant')),
                const SizedBox(height: 4),
                Grid(child: pricesList(r)),
                const SizedBox(height: 36),
                Grid(child: _body(context, false)),
                Grid(child: giftNudge(context)),
                const Padding(padding: EdgeInsets.only(top: 80), child: SiteFooter()),
              ],
            ),
          ),
          stickyReserveBar(context, r),
        ],
      );
    }
    return StickyAsidePage(
      top: [Grid(child: backLink(context)), const SizedBox(height: 20)],
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 3 / 2, child: cover(r, radius: BorderRadius.circular(24))),
          const SizedBox(height: 36),
          _head(context, true),
          const SizedBox(height: 48),
          _body(context, true),
        ],
      ),
      aside: _bookingCard(context),
    );
  }
}

String rambleTypeLabel(Ramble r) => rambleTypeLabels[r.type] ?? 'Découverte';
