import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/loading.dart';
import 'package:balade/features/admin/design/management_theme.dart';
import 'package:balade/features/navigation/public/text_links.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The top of a management page: the way [back], the title, its [actions] and its [icons] on the right, then what comes
/// [below], as a search. On a phone, where the menu has no room for it, it also carries the link to the public site.
class ManagementPageHeader extends StatelessWidget {
  const ManagementPageHeader({super.key, required this.title, this.subtitle, this.back, this.actions = const [], this.icons = const [], this.below});

  final String title;
  final String? subtitle;
  final BackLink? back;

  /// Buttons with words; they go under a title too long for them.
  final List<Widget> actions;

  /// Icon buttons, that keep the corner of the page.
  final List<Widget> icons;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final gutter = ManagementBreakpoints.gutter(context);
    final isPhone = ManagementBreakpoints.isPhone(context);
    final corner = [
      ...icons,
      if (isPhone) IconButton(tooltip: 'Voir le site public', onPressed: () => context.go('/'), icon: const Icon(LucideIcons.externalLink)),
    ];

    final heading = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: CleanBreaks(child: Text(title, style: text.displaySmall)),
        ),
        if (subtitle != null) Text(subtitle!, style: text.bodyMedium?.copyWith(color: Valeurs.couleurTexteSecond)),
      ],
    );
    final titleLine = actions.isEmpty
        ? heading
        : Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Valeurs.espace8,
            runSpacing: Valeurs.espace8,
            children: [heading, ...actions],
          );

    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, MediaQuery.paddingOf(context).top + (isPhone ? Valeurs.espace8 : Valeurs.espace24), gutter, Valeurs.espace16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The icons share the line of the way back, and leave the whole width to the title
          if (back != null)
            Row(
              children: [
                Expanded(child: back!),
                ...corner,
              ],
            ),
          if (back != null || corner.isEmpty)
            titleLine
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: titleLine),
                ...corner,
              ],
            ),
          if (below != null) ...[const SizedBox(height: Valeurs.espace8), below!],
        ],
      ),
    );
  }
}

/// A page that scrolls as a whole, its [header] with it, so that the list gets the screen. [onRefresh] reloads it when
/// it is pulled down.
class ManagementScrollPage extends StatelessWidget {
  const ManagementScrollPage({super.key, required this.header, required this.children, this.onRefresh, this.maxWidth});

  final Widget header;
  final List<Widget> children;
  final RefreshCallback? onRefresh;

  /// The widest the content gets, for a page made to be read rather than scanned.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final gutter = ManagementBreakpoints.gutter(context);
    final page = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth == null ? double.infinity : maxWidth! + 2 * gutter),
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, Valeurs.espace48),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
          ),
        ],
      ),
    );
    return onRefresh == null ? page : _PullToRefresh(onRefresh: onRefresh!, child: page);
  }
}

/// The ring that follows the finger, or a still one when the device asks for fewer animations.
class _PullToRefresh extends StatefulWidget {
  const _PullToRefresh({required this.onRefresh, required this.child});

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<_PullToRefresh> createState() => _PullToRefreshState();
}

class _PullToRefreshState extends State<_PullToRefresh> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!MediaQuery.disableAnimationsOf(context)) return RefreshIndicator(onRefresh: widget.onRefresh, child: widget.child);
    return Stack(
      children: [
        RefreshIndicator.noSpinner(onRefresh: _refresh, child: widget.child),
        if (_refreshing) const Positioned(top: Valeurs.espace16, left: 0, right: 0, child: Center(child: Loading())),
      ],
    );
  }
}
