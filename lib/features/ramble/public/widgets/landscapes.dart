import 'dart:math' as math;

import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/public/widgets/guides_line.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The narrowest a card gets beside another one, for a text at its normal size.
const _cardWidth = 248.0;

/// About the height of a card.
const _cardHeight = 460.0;

int _columnsIn(BuildContext context, double width) =>
    math.max(1, ((width + Valeurs.espace24) / (MediaQuery.textScalerOf(context).scale(_cardWidth) + Valeurs.espace24)).floor());

/// The balades one chooses from, « les Paysages »: as many cards side by side as the room allows, each part of a card as
/// high as the one of its neighbours, so that one compares the dates and the prices along a line.
class Landscapes extends StatelessWidget {
  const Landscapes({super.key, required this.rambles});

  final List<LandscapeOf> rambles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Semantics(
      role: SemanticsRole.list,
      container: true,
      explicitChildNodes: true,
      child: _AlignedGrid(
        columns: _columnsIn(context, constraints.maxWidth),
        count: rambles.length,
        card: (i, parts) =>
            _Landscape(rambles[i], parts: parts, look: _Look.at(i), narrow: constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 256),
      ),
    ),
  );
}

/// The room of four cards, while the programme loads.
class LandscapesLoading extends StatelessWidget {
  const LandscapesLoading({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final rows = (4 / _columnsIn(context, constraints.maxWidth)).ceil();
      return PublicLoading(height: rows * _cardHeight + (rows - 1) * Valeurs.espace24);
    },
  );
}

/// The programme could not be loaded: said in place of the list, never as if there were no balade.
class ProgrammeFailed extends StatelessWidget {
  const ProgrammeFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Message(
    'Vérifiez votre connexion, puis réessayez.',
    title: 'Le programme n\'a pas pu être chargé',
    kind: MessageKind.error,
    action: OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
  );
}

/// What a card shows: [sessions] holds several ones when the balade goes out more than once on that day; the
/// [otherDates] of the balade open their own page.
typedef LandscapeOf = ({List<Ramble> sessions, List<Ramble> otherDates});

/// The colours of a card and the shape of its hill. They follow its place in the list, and mean nothing else.
enum _Look {
  green(Valeurs.couleurVert, Valeurs.couleurSurface, sky: Valeurs.couleurVanille, far: Valeurs.couleurMenthe, hill: Hill.rising),
  vanilla(Valeurs.couleurVanille, Valeurs.couleurEncre, sky: Valeurs.couleurMenthe, far: Valeurs.couleurVert, hill: Hill.falling),
  mint(Valeurs.couleurMenthe, Valeurs.couleurEncre, sky: Valeurs.couleurVanille, far: Valeurs.couleurVert, hill: Hill.rising);

  const _Look(this.ground, this.ink, {required this.sky, required this.far, required this.hill});

  factory _Look.at(int place) => const [green, vanilla, mint, vanilla][place % 4];

  /// Under the words, and what they are written in.
  final Color ground;
  final Color ink;

  /// Without a picture: the background, and the hill in the distance.
  final Color sky;
  final Color far;
  final Hill hill;
}

/// « Un Paysage »: the picture of a balade closed by a hill, then when, what, where and with whom, and how much, always
/// in this order. The whole card opens [sessionToOpen]; for the keyboard and a screen reader, its title does.
class _Landscape extends StatefulWidget {
  const _Landscape(this.ramble, {required this.parts, required this.look, required this.narrow});

  final LandscapeOf ramble;
  final _PartsLink parts;
  final _Look look;

  /// With a large text on a phone, the time goes under the date rather than beside it.
  final bool narrow;

  @override
  State<_Landscape> createState() => _LandscapeState();
}

class _LandscapeState extends State<_Landscape> {
  static const _side = EdgeInsets.symmetric(horizontal: 20);

  bool _hovered = false;
  bool _reached = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final look = widget.look;
    final (:sessions, :otherDates) = widget.ramble;
    final ramble = sessions.first;
    final several = sessions.length > 1;
    final place = ramble.location?.trim() ?? '';
    final words = text.bodyLarge?.copyWith(fontSize: Valeurs.texte16, height: 1.35, color: look.ink);
    final strong = words?.copyWith(fontWeight: FontWeight.w700);

    void open() => context.go('/balades/${sessionToOpen(sessions).id}');

    final title = InkWell(
      onTap: open,
      onFocusChange: (focused) => setState(() => _reached = focused),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: Padding(
        padding: _side.copyWith(top: Valeurs.espace12, bottom: Valeurs.espace8),
        child: CleanBreaks(
          child: Text(
            ramble.title,
            style: text.headlineMedium?.copyWith(
              height: 1.12,
              color: look.ink,
              decoration: _hovered ? TextDecoration.underline : null,
              decorationColor: look.ink,
              decorationThickness: 1.5,
            ),
          ),
        ),
      ),
    );

    return Semantics(
      role: SemanticsRole.listItem,
      container: true,
      explicitChildNodes: true,
      child: FocusTraversalGroup(
        child: FocusRing(
          borderRadius: BorderRadius.circular(Valeurs.coinBloc),
          focused: _reached,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: open,
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(Valeurs.coinBloc),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  painter: _GroundPainter(look.ground),
                  child: _Parts(
                    link: widget.parts,
                    children: [
                      _Picture(ramble: ramble, look: look),
                      Padding(
                        padding: _side.copyWith(top: Valeurs.espace4),
                        child: _When(sessions: sessions, style: strong, narrow: widget.narrow),
                      ),
                      Semantics(container: true, link: true, header: true, headingLevel: 3, child: title),
                      // One part each, empty or not: a place on two lines, or none, leaves the guides level.
                      Padding(
                        padding: _side,
                        child: place.isEmpty ? null : _Line(LucideIcons.mapPin, place, style: words),
                      ),
                      Padding(
                        padding: _side.copyWith(top: ramble.guides.isEmpty ? 0 : Valeurs.espace4),
                        child: ramble.guides.isEmpty
                            ? null
                            : _Line(LucideIcons.user, guideNames(ramble.guides), semanticsLabel: 'Avec ${guideNames(ramble.guides)}', style: words),
                      ),
                      Padding(
                        padding: _side.copyWith(top: several || otherDates.isNotEmpty ? Valeurs.espace4 : 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Valeurs.espace4,
                          children: [
                            if (several)
                              for (final session in sessions) _Line(LucideIcons.clock, sessionText(session), style: strong),
                            if (otherDates.isNotEmpty)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Level with the first line of the links
                                  Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Icon(LucideIcons.calendar, size: _Line.icon, color: look.ink, applyTextScaling: true),
                                  ),
                                  const SizedBox(width: Valeurs.espace8),
                                  Expanded(
                                    child: _OtherDates(ramble: ramble, dates: otherDates, style: words),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: _side.copyWith(top: Valeurs.espace16),
                        child: _HowMuch(ramble: ramble, places: !several, look: look, style: words),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The flat colour of a card, from the hill down: behind the whole picture, it would show as a thin line around it.
class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Rect.fromLTRB(0, _Picture.height + _Picture.below - _Picture.hill, size.width, size.height), Paint()..color = color);

  @override
  bool shouldRepaint(_GroundPainter oldDelegate) => oldDelegate.color != color;
}

/// The picture of a balade; without one, or when it does not load, a hill in the distance and a character bent over the
/// date. Never a picture of something else: it would promise what one will not see. A decoration, not read out.
class _Picture extends StatelessWidget {
  const _Picture({required this.ramble, required this.look});

  static const height = 184.0;

  /// The height of its hill, and how much of it goes under the picture.
  static const hill = 52.0;
  static const below = 8.0;

  final Ramble ramble;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final url = ramble.coverUrl;
    final without = Stack(
      fit: StackFit.expand,
      children: [
        Positioned(left: 0, right: 0, bottom: 0, height: 96, child: ColoredBox(color: look.far)),
        ClipPath(
          clipper: const HillClipper(Hill.page, height: 96),
          child: ColoredBox(color: look.sky),
        ),
        const Positioned(bottom: 16, left: 0, right: 0, child: Center(child: Character(Pose.loupe, height: 116, flipped: true))),
      ],
    );
    return SizedBox(
      height: height,
      child: ClipPath(
        clipper: HillClipper(look.hill, height: hill, below: below),
        child: ColoredBox(
          color: look.sky,
          child: url == null
              ? without
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  excludeFromSemantics: true,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (_, _, _) => without,
                ),
        ),
      ),
    );
  }
}

/// « samedi 16 janvier », the day in very large, and across from it « 14h30, dure 1h30 ».
class _When extends StatelessWidget {
  const _When({required this.sessions, required this.style, required this.narrow});

  final List<Ramble> sessions;
  final TextStyle? style;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final date = sessions.first.localDate;
    if (date == null) return const SizedBox.shrink();
    final words = style?.copyWith(height: 1.15);
    final large = Theme.of(context).textTheme.displayLarge?.copyWith(
      fontSize: Valeurs.texte46,
      height: 1,
      letterSpacing: -0.02 * Valeurs.texte46,
      color: style?.color,
      fontFeatures: const [FontFeature.liningFigures()],
    );
    final weekday = DateFormat('EEEE', 'fr').format(date), month = DateFormat('MMMM', 'fr').format(date);
    final duration = sessions.first.durationText;

    final day = Semantics(
      container: true,
      label: dayInSentence(date),
      excludeSemantics: true,
      child: narrow
          ? Wrap(
              spacing: Valeurs.espace8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(weekday, style: words),
                Text('${date.day}', style: large),
                Text(month, style: words),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${date.day}', style: large),
                const SizedBox(width: Valeurs.espace8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(weekday, style: words),
                    Text(month, style: words),
                  ],
                ),
              ],
            ),
    );
    final time = MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: narrow ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(sessions.map((session) => session.hourText).join(' et '), style: words?.copyWith(fontSize: Valeurs.texte20)),
          if (duration != null)
            Text(
              'dure $duration',
              style: words?.copyWith(fontSize: Valeurs.texte14, fontWeight: FontWeight.w400),
            ),
        ],
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Valeurs.espace12,
        runSpacing: Valeurs.espace4,
        children: [day, time],
      ),
    );
  }
}

/// A place, a guide or a session, after its icon.
class _Line extends StatelessWidget {
  const _Line(this.sign, this.words, {required this.style, this.semanticsLabel});

  static const icon = 20.0;

  final IconData sign;
  final String words;
  final String? semanticsLabel;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(sign, size: icon, color: style?.color, applyTextScaling: true),
      const SizedBox(width: Valeurs.espace8),
      Expanded(
        child: Semantics(
          container: true,
          child: CleanBreaks(
            child: Text(words, semanticsLabel: semanticsLabel, style: style),
          ),
        ),
      ),
    ],
  );
}

/// « dès 15 € » under a line, and across from it the places left: plain words, on a white label from three down, in an
/// outline once full.
class _HowMuch extends StatelessWidget {
  const _HowMuch({required this.ramble, required this.places, required this.look, required this.style});

  final Ramble ramble;
  final bool places;
  final _Look look;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final from = ramble.fromPrice;
    final amount = style?.copyWith(fontSize: Valeurs.texte26, height: 1.1, fontWeight: FontWeight.w700);
    final label = ramble.isFull || ramble.isFew;
    final few = ramble.isFew;
    final left = Semantics(
      container: true,
      child: CleanBreaks(
        child: Text(
          label ? ramble.placesText : '${ramble.placesLeft} places',
          style: label ? style?.copyWith(fontWeight: FontWeight.w700, color: few ? Valeurs.couleurEncre : null) : style,
        ),
      ),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: Valeurs.espace12, bottom: Valeurs.espace16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: look.ink)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Valeurs.espace12,
        runSpacing: Valeurs.espace4,
        children: [
          if (from != null)
            Semantics(
              container: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    if (from > 0 && ramble.prices.length > 1) const TextSpan(text: 'dès '),
                    TextSpan(text: from == 0 ? 'Gratuit' : euros(from), style: amount),
                  ],
                ),
                style: style,
              ),
            ),
          if (places && ramble.placesLeft != null)
            !label
                ? left
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace8, vertical: 2),
                    decoration: BoxDecoration(
                      color: few ? Valeurs.couleurSurface : null,
                      borderRadius: BorderRadius.circular(Valeurs.coinVignette),
                      border: Border.all(color: few ? Valeurs.couleurSurface : look.ink, width: 2),
                    ),
                    child: left,
                  ),
        ],
      ),
    );
  }
}

/// « Aussi samedi 6 février, lundi 8 février et 4 autres dates »: a link for each of the first three of [dates], and how
/// many more. A day held more than once, [ramble] included, comes with its time.
class _OtherDates extends StatelessWidget {
  const _OtherDates({required this.ramble, required this.dates, required this.style});

  final Ramble ramble;
  final List<Ramble> dates;
  final TextStyle? style;

  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final days = [ramble, ...dates].map((date) => date.localDate).nonNulls.map(dayInSentence).toList();
    String label(Ramble date) {
      final day = dayInSentence(date.localDate!);
      final when = days.where((other) => other == day).length > 1 ? '$day à ${date.hourText}' : day;
      return date.isFull ? '$when, complet' : when;
    }

    final more = dates.length - _shown;
    return Wrap(
      spacing: Valeurs.espace8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Aussi', style: style),
        for (final date in dates.take(_shown))
          UnderlinedLink(label: label(date), color: style?.color ?? Valeurs.couleurEncre, onTap: () => context.go('/balades/${date.id}')),
        if (more > 0) Text('et ${more == 1 ? 'une autre date' : '$more autres dates'}', style: style),
      ],
    );
  }
}

/// The session a row of [sessions] opens: the first one with places left, else the first one.
Ramble sessionToOpen(List<Ramble> sessions) => sessions.where((session) => !session.isFull).firstOrNull ?? sessions.first;

/// « 10h, 10 places », « 14h, plus que 2 places », « 14h, complet »: a session and its places left.
String sessionText(Ramble ramble) {
  final places = ramble.placesLeft == null
      ? null
      : ramble.isFull
      ? 'complet'
      : ramble.isFew
      ? ramble.placesText.toLowerCase()
      : '${ramble.placesLeft} places';
  return [ramble.hourText, ?places].where((part) => part.isNotEmpty).join(', ');
}

/// Between the grid and one of its cards: the card gives it to its [_Parts], where the grid finds them.
class _PartsLink {
  _RenderParts? parts;
}

/// Lays the cards out in [columns], the [_Parts] of the cards of a row sharing their heights. Each card gets the link to
/// give to its parts.
class _AlignedGrid extends MultiChildRenderObjectWidget {
  _AlignedGrid({required int columns, required int count, required Widget Function(int place, _PartsLink parts) card})
    : this._(columns, [for (var i = 0; i < count; i++) _PartsLink()], card);

  _AlignedGrid._(this.columns, this._links, Widget Function(int place, _PartsLink parts) card)
    : super(children: [for (final (i, link) in _links.indexed) card(i, link)]);

  final int columns;
  final List<_PartsLink> _links;

  @override
  _RenderAlignedGrid createRenderObject(BuildContext context) => _RenderAlignedGrid(columns, _links);

  @override
  void updateRenderObject(BuildContext context, _RenderAlignedGrid renderObject) => renderObject
    ..columns = columns
    ..links = _links;
}

class _PlaceInStack extends ContainerBoxParentData<RenderBox> {}

/// A box whose children are placed by its layout, and nothing more.
abstract class _RenderPlaced extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _PlaceInStack>, RenderBoxContainerDefaultsMixin<RenderBox, _PlaceInStack> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PlaceInStack) child.parentData = _PlaceInStack();
  }

  void place(RenderBox child, Offset offset) => (child.parentData! as _PlaceInStack).offset = offset;

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}

class _RenderAlignedGrid extends _RenderPlaced {
  _RenderAlignedGrid(this._columns, this.links);

  static const _gap = Valeurs.espace24;

  int _columns;
  set columns(int value) {
    if (value == _columns) return;
    _columns = value;
    markNeedsLayout();
  }

  /// Of the cards, in their order. No layout to ask for: other links come with other cards.
  List<_PartsLink> links;

  @override
  void performLayout() {
    final width = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
    final cards = getChildrenAsList();
    var y = 0.0;
    for (var start = 0; start < cards.length; start += _columns) {
      final end = math.min(start + _columns, cards.length);
      final row = cards.sublist(start, end);
      final parts = [for (final link in links.sublist(start, end)) link.parts!];
      final wanted = [for (final part in parts) part.heightsIn(width)];
      final shared = [for (var i = 0; i < wanted.first.length; i++) wanted.map((heights) => heights[i]).reduce(math.max)];
      invokeLayoutCallback<BoxConstraints>((_) {
        for (final part in parts) {
          part.shared = shared;
        }
      });
      if (start > 0) y += _gap;
      for (final (i, card) in row.indexed) {
        card.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
        place(card, Offset(i * (width + _gap), y));
      }
      y += row.map((card) => card.size.height).reduce(math.max);
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }
}

/// The parts of a card, one under the other, each as high as the [_AlignedGrid] asks.
class _Parts extends MultiChildRenderObjectWidget {
  const _Parts({required this.link, super.children});

  final _PartsLink link;

  @override
  _RenderParts createRenderObject(BuildContext context) => link.parts = _RenderParts();

  @override
  void updateRenderObject(BuildContext context, _RenderParts renderObject) => link.parts = renderObject;
}

class _RenderParts extends _RenderPlaced {
  List<double> _shared = const [];
  set shared(List<double> value) {
    if (listEquals(value, _shared)) return;
    _shared = value;
    markNeedsLayout();
  }

  /// The height each part wants in this [width].
  List<double> heightsIn(double width) => [for (final part in getChildrenAsList()) part.getMinIntrinsicHeight(width)];

  @override
  void performLayout() {
    var y = 0.0;
    for (final (i, part) in getChildrenAsList().indexed) {
      part.layout(BoxConstraints.tightFor(width: constraints.maxWidth), parentUsesSize: true);
      place(part, Offset(0, y));
      y += i < _shared.length ? math.max(part.size.height, _shared[i]) : part.size.height;
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }
}
