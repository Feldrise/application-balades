import 'package:balade/core/widgets/loading.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/navigation/public/text_links.dart';
import 'package:balade/features/guides/providers/current_guide_provider.dart';
import 'package:balade/features/ramble/ramble_permissions.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'presence/presence_sync.dart';
import 'presence/roll_call.dart';
import 'ramble_sheet.dart';
import 'widgets/ramble_sheet_actions.dart';
import 'widgets/sheet_header.dart';
import 'widgets/sheet_ramble_panel.dart';
import 'widgets/sheet_reservations.dart';

/// The feuille de balade: who is coming first, the balade second. Tabs Participants / Balade on a phone and a tablet,
/// two columns on desktop.
class AdminRambleDetailsPage extends ConsumerStatefulWidget {
  const AdminRambleDetailsPage({super.key, required this.rambleId});

  final int rambleId;

  @override
  ConsumerState<AdminRambleDetailsPage> createState() => _AdminRambleDetailsPageState();
}

enum _Tab { participants, ramble }

class _AdminRambleDetailsPageState extends ConsumerState<AdminRambleDetailsPage> {
  _Tab _tab = _Tab.participants;

  /// The roll call is sent again when the app comes back to the foreground, often with the network.
  late final AppLifecycleListener _lifecycle;

  PresenceSync? _presence;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _presence?.send());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _reload() => ref.invalidate(rambleSheetProvider(widget.rambleId));

  @override
  Widget build(BuildContext context) {
    final sheet = ref.watch(rambleSheetProvider(widget.rambleId));
    return sheet.when(
      loading: () => const Center(child: Loading()),
      error: (error, _) => ManagementScrollPage(
        header: ManagementPageHeader(
          title: 'Feuille de balade',
          back: BackLink(label: 'Balades', onTap: () => context.go('/admin')),
        ),
        children: [ManagementLoadError(title: 'Impossible de charger la balade', retry: _reload)],
      ),
      data: _buildSheet,
    );
  }

  Widget _buildSheet(RambleSheet sheet) {
    final ramble = sheet.ramble;
    final permission = ref.watch(permissionProvider);
    final guideId = ref.watch(currentGuideProvider.select((s) => s.guide?.id));
    final canEdit = canManageRamble(permission, ramble, guideId);
    final canDuplicate = canEdit && canCreateBalade(permission, ref.watch(isFunctionalGuideProvider));
    final canCancel = !ramble.isCancelled && canDeleteRamble(permission, ramble, guideId);
    final presence = _presence = canMarkPresence(permission, ramble, guideId) ? ref.watch(presenceSyncProvider(widget.rambleId)) : null;
    final desktop = ManagementBreakpoints.hasTable(context);

    final reservations = SheetReservations(sheet: sheet, wide: desktop, onChanged: _reload, presence: presence);
    final ramblePanel = SheetRamblePanel(
      ramble: ramble,
      canEdit: canEdit,
      canDuplicate: canDuplicate,
      onCancel: canCancel
          ? () async {
              if (await cancelRambleWithConfirmation(context, ref, ramble)) _reload();
            }
          : null,
    );

    return ManagementScrollPage(
      onRefresh: () => ref.refresh(rambleSheetProvider(widget.rambleId).future),
      header: SheetHeader(
        ramble: ramble,
        numbers: SheetNumbers(sheet: sheet, presence: presence),
        icons: [
          PopupMenuButton<String>(
            tooltip: 'Plus d\'actions',
            icon: const Icon(LucideIcons.ellipsis),
            onSelected: (action) => switch (action) {
              'export' => exportParticipants(context, sheet.reservations),
              _ => copyBookerEmails(context, sheet.reservations),
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'export',
                child: ListTile(leading: Icon(LucideIcons.download), title: Text('Exporter les participants')),
              ),
              PopupMenuItem(
                value: 'emails',
                child: ListTile(leading: Icon(LucideIcons.mail), title: Text('Copier les e-mails')),
              ),
            ],
          ),
        ],
      ),
      children: [
        if (desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The keyboard goes through one column, then the other
              Expanded(child: FocusTraversalGroup(child: reservations)),
              const SizedBox(width: Valeurs.espace24),
              SizedBox(width: 336, child: FocusTraversalGroup(child: ramblePanel)),
            ],
          )
        else ...[
          SegmentedButton<_Tab>(
            showSelectedIcon: false,
            direction: narrowForText(context) ? Axis.vertical : Axis.horizontal,
            segments: [
              ButtonSegment(value: _Tab.participants, label: Text('Participants, ${sheet.placesTaken}')),
              const ButtonSegment(value: _Tab.ramble, label: Text('Balade')),
            ],
            selected: {_tab},
            onSelectionChanged: (selection) => setState(() => _tab = selection.first),
          ),
          const SizedBox(height: Valeurs.espace16),
          if (_tab == _Tab.participants) reservations else ramblePanel,
        ],
      ],
    );
  }
}
