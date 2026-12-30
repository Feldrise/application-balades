import 'dart:math' as math;

import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_ramble_details_page/ramble_page_providers.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/booking_panel.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/ramble_story.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The page of a balade `/balades/:id`: the title, when, where and with whom, the cover, the balade, the practical
/// information and the guides, with its ticket on the right on desktop, right after the title on a phone.
class PublicRambleDetailsPage extends ConsumerWidget {
  const PublicRambleDetailsPage({super.key, required this.rambleId});

  final int rambleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(rambleWithDatesProvider(rambleId));
    return page.when(
      skipLoadingOnRefresh: false,
      loading: () => PublicPage(
        children: [
          SizedBox(height: PublicLayout.top(context)),
          const PublicGrid(child: PublicLoading()),
        ],
      ),
      error: (error, _) => PublicPage(
        title: error is RambleNotFound ? 'Balade introuvable' : null,
        children: [
          SizedBox(height: PublicLayout.top(context)),
          PublicGrid(
            child: error is RambleNotFound
                ? const EmptyState(
                    living: Living.wagtail,
                    pose: Pose.loupe,
                    title: 'Cette balade est introuvable',
                    message: 'Elle a peut-être été retirée du programme.',
                    action: _AllRamblesButton(),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackLink(label: 'Toutes les balades', onTap: () => context.go('/balades')),
                      const SizedBox(height: Valeurs.espace8),
                      Message(
                        rambleLoadErrorMessage(error),
                        title: 'La balade n\'a pas pu être chargée',
                        kind: MessageKind.error,
                        action: OutlinedButton(onPressed: () => ref.invalidate(rambleWithDatesProvider(rambleId)), child: const Text('Réessayer')),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      data: (data) => PublicLayout.isWide(context) ? _WidePage(ramble: data.ramble, dates: data.dates) : _PhonePage(ramble: data.ramble, dates: data.dates),
    );
  }
}

class _AllRamblesButton extends StatelessWidget {
  const _AllRamblesButton();

  @override
  Widget build(BuildContext context) => CallToActionButton(label: 'Toutes les balades', onPressed: () => context.go('/balades'));
}

/// The way back, the title of the page, then when and where in one line, « Dimanche 20 décembre à 14h30, Concoret »,
/// then the guides with their portraits and full names.
class _Head extends StatelessWidget {
  const _Head({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) {
    final date = ramble.localDate;
    final place = ramble.location?.trim() ?? '';
    final lead = [if (date != null) '${dayLong(date)} à ${ramble.hourText}', if (place.isNotEmpty) place].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BackLink(label: 'Toutes les balades', color: Valeurs.couleurEncre, onTap: () => context.go('/balades')),
        PageHeading(title: ramble.title),
        if (lead.isNotEmpty) ...[const SizedBox(height: Valeurs.espace12), Text(capitalized(lead), style: Theme.of(context).textTheme.bodyLarge)],
        if (ramble.guides.isNotEmpty) ...[const SizedBox(height: Valeurs.espace12), GuidesLine(guides: ramble.guides)],
      ],
    );
  }
}

/// The character standing on the hill, who looks through a magnifying glass at the photo on the left: only when there
/// is a photo to look at, and the balade can still be booked.
class _Onlooker extends StatelessWidget {
  const _Onlooker({required this.ramble});

  final Ramble ramble;

  static const height = 124.0;

  static bool shows(Ramble ramble) => ramble.coverUrl != null && canReserve(ramble);

  @override
  Widget build(BuildContext context) => const Center(child: Character(Pose.loupe, height: height, flipped: true));
}

/// The photo of the balade; without one, no room is kept for it.
class _Cover extends StatelessWidget {
  const _Cover({required this.ramble});

  final Ramble ramble;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: RambleCover(ramble: ramble, borderRadius: const BorderRadius.all(Radius.circular(Valeurs.coinBloc))),
  );
}

/// On a phone: the title, the ticket, the cover, the story; the booking bar shows at the bottom of the screen once the
/// ticket has left it.
class _PhonePage extends StatefulWidget {
  const _PhonePage({required this.ramble, required this.dates});

  final Ramble ramble;
  final List<Ramble> dates;

  @override
  State<_PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<_PhonePage> {
  final _scroll = ScrollController();
  final _page = GlobalKey();
  final _panel = GlobalKey();
  bool _barShown = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateBar);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _updateBar() {
    final panel = _panel.currentContext?.findRenderObject() as RenderBox?;
    final page = _page.currentContext?.findRenderObject() as RenderBox?;
    if (panel == null || page == null || !panel.attached) return;
    final shown = canReserve(widget.ramble) && panel.localToGlobal(Offset(0, panel.size.height), ancestor: page).dy < 0;
    if (shown != _barShown) setState(() => _barShown = shown);
  }

  @override
  Widget build(BuildContext context) {
    final ramble = widget.ramble;
    return KeyedSubtree(
      key: _page,
      child: PublicPage(
        title: ramble.title,
        controller: _scroll,
        bottomBar: _barShown ? BookingBar(ramble: ramble) : null,
        children: [
          PageTop(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: Valeurs.espace12),
                _Head(ramble: ramble),
                SizedBox(height: _Onlooker.shows(ramble) ? Valeurs.espace24 : PageTop.clearance(context)),
                if (_Onlooker.shows(ramble)) _Onlooker(ramble: ramble),
              ],
            ),
          ),
          PublicGrid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KeyedSubtree(
                  key: _panel,
                  child: BookingPanel(ramble: ramble, dates: widget.dates),
                ),
                const SizedBox(height: Valeurs.espace24),
                if (ramble.coverUrl != null) ...[_Cover(ramble: ramble), const SizedBox(height: Valeurs.espace24)],
                RambleStory(ramble: ramble),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// On desktop: the title over the whole width, the character on the right; then the cover and the story on the left,
/// and on the right the ticket, which stays in view while reading and stops at the end of the content, before the footer.
class _WidePage extends StatefulWidget {
  const _WidePage({required this.ramble, required this.dates});

  final Ramble ramble;
  final List<Ramble> dates;

  @override
  State<_WidePage> createState() => _WidePageState();
}

class _WidePageState extends State<_WidePage> {
  static const _margin = Valeurs.espace24;

  final _scroll = ScrollController();
  final _row = GlobalKey();
  final _aside = GlobalKey();

  /// How far the ticket has gone down to follow the reader.
  double _down = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_follow);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the ticket under the top bar, or its end in view when it is higher than the screen, and above the end of the
  /// content. It stays in the scrolled page, so that the keyboard brings its links into view like any other.
  void _follow() {
    if (!mounted || !_scroll.hasClients) return;
    final row = _row.currentContext?.findRenderObject() as RenderBox?;
    final aside = _aside.currentContext?.findRenderObject() as RenderBox?;
    if (row == null || aside == null || !row.attached) return;
    final top = RenderAbstractViewport.of(row).getOffsetToReveal(row, 0).offset;
    final view = _scroll.position.viewportDimension;
    final height = aside.size.height;
    final double wanted = height + 2 * _margin <= view ? _scroll.offset + _margin - top : _scroll.offset + view - _margin - height - top;
    final down = wanted.clamp(0.0, math.max(0.0, row.size.height - height)).toDouble();
    if (down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final ramble = widget.ramble;
    // Again after each layout, e.g. when « Voir les N dates » opens
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());

    return PublicPage(
      title: ramble.title,
      controller: _scroll,
      children: [
        PageTop(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: Valeurs.espace16, bottom: PageTop.clearance(context)),
                  child: _Head(ramble: ramble),
                ),
              ),
              const SizedBox(width: Valeurs.espace48),
              SizedBox(
                width: PublicColumns.asideWidth,
                child: _Onlooker.shows(ramble) ? _Onlooker(ramble: ramble) : null,
              ),
            ],
          ),
        ),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                key: _row,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: FocusTraversalGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (ramble.coverUrl != null) ...[_Cover(ramble: ramble), const SizedBox(height: Valeurs.espace24)],
                          RambleStory(ramble: ramble),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: Valeurs.espace48),
                  // Moved straight inside the row, as high as the content: a box between them would stop the touches
                  Transform.translate(
                    offset: Offset(0, _down),
                    child: SizedBox(
                      key: _aside,
                      width: PublicColumns.asideWidth,
                      child: FocusTraversalGroup(
                        child: BookingPanel(ramble: ramble, dates: widget.dates),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
