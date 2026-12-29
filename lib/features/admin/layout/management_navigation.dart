import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/permission.dart';
import 'package:flutter/material.dart';

/// An entry of the management area navigation (sidebar, icon rail or bottom bar).
class ManagementDestination {
  const ManagementDestination({required this.icon, required this.selectedIcon, required this.label, required this.route});

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}

const _balades = ManagementDestination(icon: LucideIcons.mountain, selectedIcon: LucideIcons.mountain, label: 'Balades', route: '/admin');
const _reservations = ManagementDestination(icon: LucideIcons.receiptText, selectedIcon: LucideIcons.receiptText, label: 'Réservations', route: '/admin/reservations');
const _guides = ManagementDestination(icon: LucideIcons.users, selectedIcon: LucideIcons.users, label: 'Guides', route: '/admin/guides');
const _giftVouchers = ManagementDestination(icon: LucideIcons.gift, selectedIcon: LucideIcons.gift, label: 'Bons cadeaux', route: '/admin/bons-cadeaux');
const _settings = ManagementDestination(icon: LucideIcons.settings, selectedIcon: LucideIcons.settings, label: 'Paramètres', route: '/admin/parametres');
const _myProfile = ManagementDestination(icon: LucideIcons.circleUser, selectedIcon: LucideIcons.circleUser, label: 'Mon profil', route: '/admin/mon-profil');

/// The entries the signed-in account sees: Guides for an admin, Bons cadeaux for whoever manages gift vouchers
/// ([giftVouchers]: a collector, current or former, or an admin managing the payments), Paramètres for an admin
/// managing the payments, Mon profil for a guide.
List<ManagementDestination> managementDestinations(Permission? permission, {bool giftVouchers = false}) {
  if (permission == null) return const [];
  return [
    _balades,
    _reservations,
    if (permission.isAdmin()) _guides,
    if (giftVouchers) _giftVouchers,
    if (permission.isAdmin() && permission.canManagePayments()) _settings,
    if (permission.isGuide()) _myProfile,
  ];
}

/// Index in [destinations] of the entry [path] belongs to; balade pages belong to Balades.
int selectedDestination(List<ManagementDestination> destinations, String path) {
  for (var i = 0; i < destinations.length; i++) {
    if (destinations[i].route != '/admin' && path.startsWith(destinations[i].route)) return i;
  }
  return destinations.indexWhere((d) => d.route == '/admin');
}

bool isAdminOnlyRoute(String path) {
  return path.startsWith('/admin/guides') || path.startsWith('/admin/parametres');
}
