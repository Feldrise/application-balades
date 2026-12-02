import 'package:balade/features/navigation/public/public_footer.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A page of the public site: its content scrolls under the top bar of the shell and ends with the [PublicFooter],
/// at the bottom of the screen when the content is short.
///
/// Give [children] for a plain page (each child takes the whole width: wrap the content in a [PublicGrid]), or
/// [slivers] for a long or lazy list. Mind that a widget inside a sliver only moves on the next layout: in a test,
/// pump between `ensureVisible` and `tap`. [bottomBar] stays fixed at the bottom of the screen, e.g. a booking bar.
class PublicPage extends StatelessWidget {
  const PublicPage({super.key, this.children = const [], this.slivers, this.controller, this.bottomBar});

  final List<Widget> children;
  final List<Widget>? slivers;
  final ScrollController? controller;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final footer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room for the man with binoculars standing on the footer
        SizedBox(height: PublicFooter.illustrationOverhang(context) + 24),
        const PublicFooter(),
      ],
    );

    return Scaffold(
      backgroundColor: Charte.background,
      bottomNavigationBar: bottomBar,
      body: slivers == null
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                controller: controller,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  // At least the screen high, the space left going between the content and the footer
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                      footer,
                    ],
                  ),
                ),
              ),
            )
          : CustomScrollView(
              controller: controller,
              slivers: [
                ...slivers!,
                SliverLayoutBuilder(
                  builder: (context, constraints) => SliverToBoxAdapter(
                    // The footer sits at the bottom of the screen when the slivers above are short
                    child: _BottomAligned(minHeight: constraints.viewportMainAxisExtent - constraints.precedingScrollExtent, child: footer),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Sizes itself to its child, but at least [minHeight] high, with the child at the bottom.
class _BottomAligned extends SingleChildRenderObjectWidget {
  const _BottomAligned({required this.minHeight, required super.child});

  final double minHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBottomAligned(minHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderBottomAligned renderObject) => renderObject.minHeight = minHeight;
}

class _RenderBottomAligned extends RenderShiftedBox {
  _RenderBottomAligned(this._minHeight) : super(null);

  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(BoxConstraints(minWidth: constraints.maxWidth, maxWidth: constraints.maxWidth), parentUsesSize: true);
    final height = child.size.height > _minHeight ? child.size.height : _minHeight;
    size = constraints.constrain(Size(constraints.maxWidth, height));
    (child.parentData! as BoxParentData).offset = Offset(0, size.height - child.size.height);
  }
}
