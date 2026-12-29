import 'package:balade/core/widgets/focus_loop.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/layout/management_navigation.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/guides/providers/current_guide_provider.dart';
import 'package:balade/features/navigation/public/message.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The shell of the management area, separate from the public site: its green menu, and the page beside or above it.
/// It has no header bar: each page brings its own [ManagementPageHeader].
class ManagementLayout extends ConsumerWidget {
  const ManagementLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(permissionProvider);
    final giftVouchers = ref.watch(giftVoucherAccessProvider).value?.manage ?? false;
    final destinations = managementDestinations(permission, giftVouchers: giftVouchers);
    final selected = selectedDestination(destinations, GoRouterState.of(context).uri.path);
    final guideStatus = ref.watch(currentGuideProvider.select((s) => s.status));
    final showUnlinkedNotice = permission?.isGuide() == true && guideStatus == CurrentGuideStatus.unlinked;
    void go(int index) => context.go(destinations[index].route);

    final content = Column(
      children: [
        if (showUnlinkedNotice) const _UnlinkedNotice(),
        Expanded(child: child),
      ],
    );

    ManagementMenu menu(ManagementMenuPlace place) => ManagementMenu(
      place: place,
      entries: [for (final d in destinations) (d.icon, d.label)],
      selected: selected,
      onSelected: go,
      onPublicSite: () => context.go('/'),
    );

    final wide = ManagementBreakpoints.isDesktop(context);
    return Theme(
      data: managementTheme(Theme.of(context), wide: wide),
      child: FocusLoop(
        child: ManagementBreakpoints.isPhone(context)
            ? Scaffold(
                body: FocusPart(order: 1, child: content),
                bottomNavigationBar: FocusPart(order: 2, asWritten: true, child: menu(ManagementMenuPlace.bottom)),
              )
            : Scaffold(
                // From right to left, so that the menu is painted after the page: the modal barrier of the page's route takes
                // whatever is painted before it from screen readers
                body: Row(
                  textDirection: TextDirection.rtl,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: FocusPart(order: 2, child: content)),
                    FocusPart(order: 1, asWritten: true, child: menu(wide ? ManagementMenuPlace.side : ManagementMenuPlace.rail)),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Tells a guide whose account is not linked yet why the list is empty.
class _UnlinkedNotice extends StatelessWidget {
  const _UnlinkedNotice();

  @override
  Widget build(BuildContext context) {
    final gutter = ManagementBreakpoints.gutter(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(gutter, Valeurs.espace16, gutter, 0),
        child: const Message('Votre compte n\'est pas encore lié à un profil guide. Contactez un administrateur.', kind: MessageKind.warning),
      ),
    );
  }
}
