import 'package:balade/core/widgets/whole_words.dart';
import 'package:balade/features/navigation/public/choice_button.dart';
import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/constants.dart';
import 'package:balade/core/widgets/loading_overlay.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/admin/layout/admin_access_denied_page.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/guides/dialogs/add_guide_dialog.dart';
import 'package:balade/features/guides/dialogs/edit_guide_dialog.dart';
import 'package:balade/features/guides/guides_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminGuidesPage extends ConsumerStatefulWidget {
  const AdminGuidesPage({super.key});

  @override
  ConsumerState<AdminGuidesPage> createState() => _AdminGuidesPageState();
}

class _AdminGuidesPageState extends ConsumerState<AdminGuidesPage> {
  List<Guide> _guides = [];
  bool _isLoading = true;
  String? _error;
  String _search = '';
  bool? _activeFilter;

  @override
  void initState() {
    super.initState();
    _loadGuides();
  }

  Future<void> _loadGuides() async {
    setState(() {
      _isLoading = _guides.isEmpty;
      _error = null;
    });

    try {
      final token = ref.read(authenticationProvider)?.token;
      final guides = await GuidesService.instance.fetchGuides(_search, isActive: _activeFilter, authorization: token);
      if (mounted) {
        setState(() {
          _guides = guides;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addGuide() async {
    await showDialog(
      context: context,
      builder: (context) => const LoadingOverlay(child: AddGuideDialog()),
    );
    _loadGuides();
  }

  Future<void> _editGuide(int guideId) async {
    await showDialog(
      context: context,
      builder: (context) => LoadingOverlay(child: EditGuideDialog(guideId: guideId)),
    );
    _loadGuides();
  }

  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(permissionProvider);
    if (permission?.isAdmin() != true && permission?.canCreateUser() != true) {
      return const AdminAccessDeniedPage();
    }

    return ManagementScrollPage(
      onRefresh: _loadGuides,
      header: ManagementPageHeader(
        title: 'Guides',
        actions: [FilledButton.icon(onPressed: _addGuide, icon: const Icon(LucideIcons.plus), label: const Text('Nouveau guide'))],
        below: ManagementSearchField(
          label: 'Rechercher un guide',
          onChanged: (value) {
            _search = value;
            _loadGuides();
          },
        ),
      ),
      children: [
        Wrap(
          spacing: Valeurs.espace8,
          runSpacing: Valeurs.espace8,
          children: [
            for (final (label, value) in [('Tous', null), ('Actifs', true), ('Inactifs', false)])
              ChoiceButton(
                label: label,
                background: Valeurs.couleurSurface,
                selected: _activeFilter == value,
                onTap: () {
                  setState(() => _activeFilter = value);
                  _loadGuides();
                },
              ),
          ],
        ),
        const SizedBox(height: Valeurs.espace16),
        if (_isLoading)
          const ManagementLoading()
        else if (_error != null)
          ManagementLoadError(title: 'Impossible de charger les guides', retry: _loadGuides)
        else if (_guides.isEmpty)
          const ManagementPanel(
            children: [ManagementEmptyState(title: 'Aucun guide trouvé', message: 'Essayez un autre nom, ou « Tous ».')],
          )
        else
          ManagementTable(
            caption: '${_guides.length} ${_guides.length > 1 ? 'guides' : 'guide'}',
            rows: [for (final guide in _guides) _GuideRow(guide: guide, onTap: () => _editGuide(guide.id))],
          ),
      ],
    );
  }
}

/// What a guide without a first or last name is called in the list.
const unnamedGuideLabel = 'Guide sans nom';

String guideDisplayName(Guide guide) {
  final name = '${guide.firstName} ${guide.lastName}'.trim();
  return name.isEmpty ? unnamedGuideLabel : name;
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.guide, required this.onTap});

  final Guide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = guideDisplayName(guide);
    final hasAvatar = guide.avatar != null && guide.avatar!.isNotEmpty;
    final specialties = guide.specialties?.trim() ?? '';

    return ManagementRow(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Valeurs.couleurFond,
            foregroundColor: Valeurs.couleurVert,
            backgroundImage: hasAvatar ? NetworkImage('$kBaseUrl/uploads/guide/${guide.id}/${guide.avatar!}') : null,
            child: hasAvatar
                ? null
                : (guide.firstName.isEmpty
                      ? const Icon(LucideIcons.user, size: 20)
                      : Text(guide.firstName[0].toUpperCase(), style: TableText.name(context)?.copyWith(color: Valeurs.couleurVert))),
          ),
          const SizedBox(width: Valeurs.espace12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TableText.name(context)?.copyWith(color: guide.firstName.isEmpty && guide.lastName.isEmpty ? Valeurs.couleurTexteSecond : null),
                ),
                WholeWords(
                  child: Text(guide.email, style: TableText.detail(context), maxLines: TableText.lines(context)),
                ),
                if (specialties.isNotEmpty)
                  WholeWords(
                    child: Text(specialties, style: TableText.detail(context), maxLines: TableText.lines(context)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Valeurs.espace8),
          StatusText(guide.isActive ? 'Actif' : 'Inactif', tone: guide.isActive ? StatusTone.good : StatusTone.plain, dense: true),
          const SizedBox(width: Valeurs.espace8),
          const Icon(LucideIcons.chevronRight, color: Valeurs.couleurTexteSecond),
        ],
      ),
    );
  }
}
