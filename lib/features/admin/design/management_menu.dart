import 'package:balade/core/widgets/whole_words.dart';
import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Where the menu stands: beside the page with its words, beside it with its icons alone, or under it.
enum ManagementMenuPlace { side, rail, bottom }

/// The green menu of the Espace guide: an icon and a word per place, the current one white. On a phone it goes under the
/// thumb; on a tablet its icons stay alone, named on hover and for a screen reader.
class ManagementMenu extends StatelessWidget {
  const ManagementMenu({super.key, required this.place, required this.entries, required this.selected, required this.onSelected, required this.onPublicSite});

  final ManagementMenuPlace place;

  /// The icon and the word of each place.
  final List<(IconData, String)> entries;
  final int selected;
  final ValueChanged<int> onSelected;

  /// The way to the public site; on a phone, the header of the page carries it instead.
  final VoidCallback onPublicSite;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: 'Espace guide',
      child: Material(
        color: Valeurs.couleurVert,
        child: place == ManagementMenuPlace.bottom ? _bottom(context) : _side(context, words: place == ManagementMenuPlace.side),
      ),
    );
  }

  Widget _side(BuildContext context, {required bool words}) {
    Widget entry(IconData icon, String label, {bool current = false, required VoidCallback onTap}) => Padding(
      padding: const EdgeInsets.only(bottom: Valeurs.espace4),
      child: _Entry(icon: icon, label: label, current: current, onTap: onTap, layout: words ? _EntryLayout.row : _EntryLayout.icon),
    );

    return SafeArea(
      right: false,
      child: SizedBox(
        // A little wider for a large text, that keeps the same size from one place to the other
        width: words ? 216 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.25) : 76,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: words ? Valeurs.espace12 : Valeurs.espace8, vertical: Valeurs.espace16),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: Valeurs.espace16),
                      padding: EdgeInsets.all(words ? Valeurs.espace12 : Valeurs.espace8),
                      decoration: BoxDecoration(color: Valeurs.couleurSurface, borderRadius: BorderRadius.circular(Valeurs.coinBouton)),
                      child: words ? const AppLogo(height: 48) : const AppLogo.badge(height: 32),
                    ),
                    for (final (i, (icon, label)) in entries.indexed) entry(icon, label, current: i == selected, onTap: () => onSelected(i)),
                    const Spacer(),
                    entry(LucideIcons.externalLink, 'Voir le site public', onTap: onPublicSite),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottom(BuildContext context) {
    final style = _Entry.style(context, _EntryLayout.column);
    // As the bars of Material: past this size the words would take the page
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

    double widthOf(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final width = painter.minIntrinsicWidth;
      painter.dispose();
      return width < Valeurs.pageCible ? Valeurs.pageCible : width.ceilToDouble() + 6;
    }

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Valeurs.espace4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Each entry as wide as its longest word asks; a second line when they do not all fit
              final lines = <List<int>>[[]];
              final widths = [for (final (_, label) in entries) widthOf(label)];
              var used = 0.0;
              for (var i = 0; i < entries.length; i++) {
                if (used + widths[i] > constraints.maxWidth && lines.last.isNotEmpty) {
                  lines.add([]);
                  used = 0;
                }
                lines.last.add(i);
                used += widths[i];
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final line in lines)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final i in line)
                            Expanded(
                              flex: widths[i].round(),
                              child: _Entry(
                                icon: entries[i].$1,
                                label: entries[i].$2,
                                current: i == selected,
                                onTap: () => onSelected(i),
                                layout: _EntryLayout.column,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _EntryLayout { row, column, icon }

class _Entry extends StatelessWidget {
  const _Entry({required this.icon, required this.label, required this.current, required this.onTap, required this.layout});

  final IconData icon;
  final String label;
  final bool current;
  final VoidCallback onTap;
  final _EntryLayout layout;

  static TextStyle style(BuildContext context, _EntryLayout layout) =>
      Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: layout == _EntryLayout.column ? Valeurs.texte14 : Valeurs.texte16, height: 1.2);

  @override
  Widget build(BuildContext context) {
    final color = current ? Valeurs.couleurVert : Valeurs.couleurSurface;
    final corners = BorderRadius.circular(Valeurs.coinBouton);
    final sign = Icon(icon, color: color);
    Widget word({TextAlign? align}) => WholeWords(
      child: Text(
        label,
        textAlign: align,
        style: style(context, layout).copyWith(color: color),
      ),
    );

    final entry = Semantics(
      container: true,
      link: true,
      selected: current,
      label: label,
      child: FocusRing(
        borderRadius: corners,
        // On the white entry as on the green around it
        color: current ? Valeurs.couleurEncre : Valeurs.couleurSurface,
        gap: -FocusRing.width,
        child: Material(
          color: current ? Valeurs.couleurSurface : Colors.transparent,
          borderRadius: corners,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Valeurs.pageCible),
                child: switch (layout) {
                  _EntryLayout.icon => Center(heightFactor: 1, child: sign),
                  _EntryLayout.row => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace12, vertical: Valeurs.espace4),
                    child: Row(
                      children: [
                        sign,
                        const SizedBox(width: Valeurs.espace12),
                        Expanded(child: word()),
                      ],
                    ),
                  ),
                  _EntryLayout.column => Padding(
                    padding: const EdgeInsets.symmetric(vertical: Valeurs.espace8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        sign,
                        word(align: TextAlign.center),
                      ],
                    ),
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
    return layout == _EntryLayout.icon ? Tooltip(message: label, excludeFromSemantics: true, child: entry) : entry;
  }
}
