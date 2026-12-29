import 'package:balade/core/motion.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/presented_guides.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The filters of the catalogue: the words searched, then where, when (the [calendar]) and with whom. The list changes
/// at once. On a phone they fold behind one line, so that the balades come first.
class CatalogueFilters extends StatefulWidget {
  const CatalogueFilters({
    super.key,
    required this.search,
    required this.zone,
    required this.onZone,
    required this.calendar,
    required this.guides,
    required this.guide,
    required this.onGuide,
  });

  final TextEditingController search;
  final String? zone;
  final ValueChanged<String?> onZone;
  final Widget calendar;
  final List<Guide> guides;
  final Guide? guide;
  final ValueChanged<Guide?> onGuide;

  @override
  State<CatalogueFilters> createState() => _CatalogueFiltersState();
}

class _CatalogueFiltersState extends State<CatalogueFilters> {
  /// Folded at first; on desktop, everything always shows.
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget group(String question, Widget choices) => Padding(
      padding: const EdgeInsets.only(top: Valeurs.espace24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, headingLevel: 3, child: Text(question, style: text.titleMedium)),
          const SizedBox(height: Valeurs.espace8),
          choices,
        ],
      ),
    );
    Widget choices(List<Widget> buttons) => Wrap(spacing: Valeurs.espace8, runSpacing: Valeurs.espace8, children: buttons);

    final filters = Padding(
      padding: const EdgeInsets.all(Valeurs.espace16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabelledField(
            label: 'Rechercher une balade',
            controller: widget.search,
            hint: 'Champignons, Paimpont…',
            icon: LucideIcons.search,
            textInputAction: TextInputAction.search,
          ),
          group(
            'Où\u00a0?',
            choices([
              for (final MapEntry(key: value, value: label) in rambleZoneLabels.entries)
                ChoiceButton(label: label, selected: widget.zone == value, onTap: () => widget.onZone(widget.zone == value ? null : value)),
            ]),
          ),
          group('Quand\u00a0?', widget.calendar),
          if (widget.guides.isNotEmpty)
            group(
              'Avec qui\u00a0?',
              choices([
                for (final guide in widget.guides)
                  ChoiceButton(
                    label: guide.shortName,
                    leading: GuidePortrait(guide: guide, size: 28),
                    selected: widget.guide?.id == guide.id,
                    onTap: () => widget.onGuide(widget.guide?.id == guide.id ? null : guide),
                  ),
              ]),
            ),
        ],
      ),
    );
    if (PublicLayout.isWide(context)) return PublicBlock(padding: EdgeInsets.zero, child: filters);

    final chosen = [?rambleZoneLabels[widget.zone], ?widget.guide?.shortName, if (widget.search.text.trim().isNotEmpty) '« ${widget.search.text.trim()} »'];
    return PublicBlock(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: FocusRing(
              borderRadius: BorderRadius.circular(Valeurs.coinBloc),
              child: InkWell(
                onTap: () => setState(() => _open = !_open),
                borderRadius: BorderRadius.circular(Valeurs.coinBloc),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace16, vertical: Valeurs.espace8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            // Folded, the choices still show
                            chosen.isEmpty ? 'Choisir un lieu, une date, un guide' : 'Vos choix : ${chosen.join(', ')}',
                            // A place chosen reads in ink, at 7:1
                            style: text.labelLarge?.copyWith(color: chosen.isEmpty ? Valeurs.couleurVert : Valeurs.couleurEncre),
                          ),
                        ),
                        const SizedBox(width: Valeurs.espace8),
                        AnimatedRotation(turns: _open ? 0.5 : 0, duration: gestureDuration(context), child: const Icon(LucideIcons.chevronDown)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_open) filters,
        ],
      ),
    );
  }
}
