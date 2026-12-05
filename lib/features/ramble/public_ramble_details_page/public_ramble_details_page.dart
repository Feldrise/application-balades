import 'dart:math' as math;

import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_ramble_details_page/ramble_page_providers.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/booking_panel.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/ramble_story.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The page of a balade `/balades/:id`: the theme, zone and duration, the title and the guides, then the booking
/// panel (right after the title on a phone, fixed on the right on desktop), then the balade, the practical information
/// and the guides.
class PublicRambleDetailsPage extends ConsumerWidget {
  const PublicRambleDetailsPage({super.key, required this.rambleId});

  final int rambleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(rambleWithDatesProvider(rambleId));
    return page.when(
      skipLoadingOnRefresh: false,
      loading: () => const PublicPage(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
      error: (error, _) => PublicPage(
        children: [
          const SizedBox(height: 56),
          PublicGrid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (error is RambleNotFound) ...[
                  Text('Cette balade est introuvable', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text('Elle a peut-être été retirée du programme.'),
                ] else ...[
                  Text('La balade n\'a pas pu être chargée', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(rambleLoadErrorMessage(error)),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton(onPressed: () => ref.invalidate(rambleWithDatesProvider(rambleId)), child: const Text('Réessayer')),
                    OutlinedButton(onPressed: () => context.go('/balades'), child: const Text('Toutes les balades')),
                  ],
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

/// The title of the page, then when and where in one green line, « Dimanche 20 décembre à 14h30, Concoret », then
/// the guides with their portraits and full names.
class _Head extends StatelessWidget {
  const _Head({required this.ramble, required this.wide});

  final Ramble ramble;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = ramble.localDate;
    final place = ramble.location?.trim() ?? '';
    final lead = [if (date != null) '${dayLong(date)} à ${ramble.hourText}', if (place.isNotEmpty) place].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          headingLevel: 1,
          child: Text(ramble.title, style: text.displaySmall?.copyWith(fontSize: wide ? 44 : 30)),
        ),
        if (lead.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            capitalized(lead),
            style: text.headlineSmall?.copyWith(fontSize: wide ? 22 : 19, color: Charte.shadowGreen),
          ),
        ],
        const SizedBox(height: 16),
        GuidesLine(guides: ramble.guides, fullNames: true, size: wide ? 36 : 32, style: text.labelLarge?.copyWith(fontSize: 15)),
      ],
    );
  }
}

/// On a phone: the cover with a round back button, the title, the booking panel, the story; the booking bar shows at
/// the bottom of the screen once the panel has left it.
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
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RambleCover(ramble: ramble),
                Positioned(
                  left: 12,
                  top: 12,
                  child: IconButton.filled(
                    tooltip: 'Toutes les balades',
                    style: IconButton.styleFrom(backgroundColor: Charte.surface, foregroundColor: Charte.shadowGreen),
                    onPressed: () => context.go('/balades'),
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PublicGrid(child: _Head(ramble: ramble, wide: false)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: KeyedSubtree(
              key: _panel,
              child: BookingPanel(ramble: ramble, dates: widget.dates, wide: false),
            ),
          ),
          const SizedBox(height: 44),
          PublicGrid(child: RambleStory(ramble: ramble, wide: false)),
        ],
      ),
    );
  }
}

/// On desktop: « ← Toutes les balades », then the title, the cover and the story on the left, and the booking panel
/// (400 px) on the right, which stays in view while reading and stops at the end of the content, before the footer.
class _WidePage extends StatefulWidget {
  const _WidePage({required this.ramble, required this.dates});

  final Ramble ramble;
  final List<Ramble> dates;

  @override
  State<_WidePage> createState() => _WidePageState();
}

class _WidePageState extends State<_WidePage> {
  static const _asideWidth = 400.0, _gap = 56.0, _asideMargin = 24.0;

  final _scroll = ScrollController();
  final _stack = GlobalKey();
  final _row = GlobalKey();
  final _aside = GlobalKey();
  double _asideTop = 0;
  double _asideHeight = 0;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_place);
    WidgetsBinding.instance.addPostFrameCallback((_) => _place());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the panel in view, aligned on the content and above the end of it.
  void _place() {
    if (!mounted) return;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final row = _row.currentContext?.findRenderObject() as RenderBox?;
    final aside = _aside.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || row == null || aside == null || !row.attached) return;
    final rowTop = row.localToGlobal(Offset.zero, ancestor: stack).dy;
    final height = aside.size.height;
    final top = math.min(math.max(rowTop, _asideMargin), math.max(rowTop + row.size.height - height, rowTop));
    if (top != _asideTop || height != _asideHeight || !_placed) {
      setState(() {
        _asideTop = top;
        _asideHeight = height;
        _placed = true;
      });
    }
  }

  /// The mouse wheel over the panel scrolls the page under it.
  void _scrollPage(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scroll.hasClients) return;
    final position = _scroll.position;
    _scroll.jumpTo((position.pixels + event.scrollDelta.dy).clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final ramble = widget.ramble;
    final width = MediaQuery.sizeOf(context).width;
    final right = math.max(0.0, (width - PublicLayout.maxWidth) / 2) + PublicLayout.margin(context);
    // Measures the panel again after each layout, e.g. when « Voir les N dates » opens
    WidgetsBinding.instance.addPostFrameCallback((_) => _place());

    return Stack(
      key: _stack,
      children: [
        PublicPage(
          title: ramble.title,
          controller: _scroll,
          children: [
            const SizedBox(height: 32),
            PublicGrid(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => context.go('/balades'),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Toutes les balades'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            PublicGrid(
              child: Row(
                key: _row,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Head(ramble: ramble, wide: true),
                        const SizedBox(height: 28),
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: RambleCover(ramble: ramble, borderRadius: BorderRadius.circular(14)),
                        ),
                        const SizedBox(height: 48),
                        RambleStory(ramble: ramble, wide: true),
                      ],
                    ),
                  ),
                  // The room of the panel, as high as it so that the footer never goes under it
                  SizedBox(width: _gap + _asideWidth, height: _asideHeight),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          right: right,
          top: _asideTop,
          width: _asideWidth,
          child: Opacity(
            opacity: _placed ? 1 : 0,
            child: Listener(
              onPointerSignal: _scrollPage,
              child: KeyedSubtree(
                key: _aside,
                child: BookingPanel(ramble: ramble, dates: widget.dates, wide: true),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
