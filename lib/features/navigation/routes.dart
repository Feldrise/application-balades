import 'package:balade/core/widgets/loading_overlay.dart';
import 'package:balade/features/admin/guide_profile/guide_profile_page.dart';
import 'package:balade/features/admin/guides_management/admin_guides_page.dart';
import 'package:balade/features/admin/layout/admin_shell.dart';
import 'package:balade/features/admin/ramble_details_page/admin_ramble_details_page.dart';
import 'package:balade/features/admin/rambles_management/admin_rambles_page.dart';
import 'package:balade/features/admin/reservations_management/admin_reservations_page.dart';
import 'package:balade/features/admin/settings/admin_settings_page.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/authentication/login_page.dart';
import 'package:balade/features/gift_vouchers/management/managed_gift_voucher_page.dart';
import 'package:balade/features/gift_vouchers/management/managed_gift_vouchers_page.dart';
import 'package:balade/features/gift_vouchers/management/new_payout_page.dart';
import 'package:balade/features/gift_vouchers/management/offer_gift_voucher_page.dart';
import 'package:balade/features/gift_vouchers/management/payouts_page.dart';
import 'package:balade/features/gift_vouchers/owed_gift_vouchers_page.dart';
import 'package:balade/prototype/accueil/accueil_shell.dart';
import 'package:balade/features/ramble/add_ramble_page/add_ramble_page.dart';
import 'package:balade/features/ramble/edit_ramble_page/edit_ramble_page.dart';
import 'package:balade/prototype/charte/charte_specimen_page.dart';
import 'package:balade/prototype/catalogue/catalogue_shell.dart';
import 'package:balade/prototype/bon_cadeau/bon_cadeau_shell.dart';
import 'package:balade/prototype/tunnel/tunnel_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

CustomTransitionPage<dynamic> _buildPageWithDefaultTransition<T>({required BuildContext context, required GoRouterState state, required Widget child}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // return ScaleTransition(
      //   scale: CurveTween(curve: Curves.easeInOutCirc).animate(animation),
      //   child: child,
      // );

      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOutCirc).animate(animation),
        child: child,
      );
    },
  );
}

/// The management area, opened signed out, goes through the single login screen and comes back to the page asked.
String? _loginBeforeManagementArea(BuildContext context, GoRouterState state) {
  final path = state.uri.path;
  if (path != '/admin' && !path.startsWith('/admin/')) return null;
  if (ProviderScope.containerOf(context, listen: false).read(authenticationProvider) != null) return null;
  return Uri(path: '/connexion', queryParameters: {'redirection': state.uri.toString()}).toString();
}

/// The routes of the app. [refreshListenable] re-runs the redirections, e.g. on login and logout.
GoRouter router(AuthedUser? loggedUser, {String initialLocation = '/', Listenable? refreshListenable}) => GoRouter(
  initialLocation: initialLocation,
  refreshListenable: refreshListenable,
  redirect: _loginBeforeManagementArea,
  routes: [
    // PROTOTYPE — throwaway, charte graphique
    GoRoute(
      path: '/prototype/charte',
      builder: (context, state) => CharteSpecimenPage(variant: state.uri.queryParameters['variant']),
    ),
    ShellRoute(
      // PROTOTYPE — throwaway (proto/accueil-navigation) : navigation et accueil en trois variantes, au lieu de MainPage
      builder: (context, state, child) => ProtoPublicShell(
        path: state.uri.path,
        child: LoadingOverlay(child: child),
      ),
      routes: [
        GoRoute(
          path: "/",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ProtoHome(variant: state.uri.queryParameters['variant']),
          ),
        ),
        GoRoute(
          path: "/balades",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ProtoCatalogue(state: state),
          ), // PROTOTYPE — proto/catalogue-fiche, au lieu de PublicRamblesPage
          routes: [
            GoRoute(
              path: "/:id",
              pageBuilder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                if (id == null) {
                  return _buildPageWithDefaultTransition(
                    context: context,
                    state: state,
                    child: const Scaffold(body: Center(child: Text('ID de balade invalide'))),
                  );
                }
                return _buildPageWithDefaultTransition(
                  context: context,
                  state: state,
                  child: ProtoFiche(id: id, state: state), // PROTOTYPE — proto/catalogue-fiche, au lieu de PublicRambleDetailsPage
                );
              },
              routes: [
                // PROTOTYPE — proto/tunnel-reservation : la réservation en page (B, C) ou en feuille sur la fiche (A)
                GoRoute(
                  path: "reserver",
                  pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                    context: context,
                    state: state,
                    child: ProtoReserve(id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0, state: state),
                  ),
                ),
              ],
            ),
          ],
        ),
        // PROTOTYPE — proto/tunnel-reservation : Mes réservations, détail, confirmation et paiement factices, en trois variantes
        GoRoute(
          path: "/mes-reservations",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ProtoReservations(state: state),
          ),
          routes: [
            GoRoute(
              path: ":id",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: ProtoResaPage(id: int.tryParse(state.pathParameters['id'] ?? ''), state: state, screen: ''),
              ),
              routes: [
                for (final screen in ['reservee', 'confirmer', 'paiement', 'payee'])
                  GoRoute(
                    path: screen,
                    pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                      context: context,
                      state: state,
                      child: ProtoResaPage(id: int.tryParse(state.pathParameters['id'] ?? ''), state: state, screen: screen),
                    ),
                  ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: "/bon-cadeau",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: ProtoBonCadeau(state: state),
          ), // PROTOTYPE — proto/bon-cadeau, au lieu de GiftVoucherPurchasePage
          routes: [
            GoRoute(
              path: "solde",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: ProtoSolde(state: state),
              ), // PROTOTYPE — proto/bon-cadeau, au lieu de GiftVoucherBalancePage
            ),
          ],
        ),
        GoRoute(
          path: "/connexion",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context,
            state: state,
            child: LoginPage(email: state.uri.queryParameters['email'], redirection: state.uri.queryParameters['redirection']),
          ),
        ),
        GoRoute(
          path: "/mon-compte",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const _AccountPage()),
        ),
        GoRoute(
          path: "/aide",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const _HelpPage()),
        ),
      ],
    ),
    // Management area: its own shell, separate from the public site
    ShellRoute(
      builder: (context, state, child) => LoadingOverlay(child: AdminShell(child: child)),
      routes: [
        GoRoute(
          path: "/admin",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const AdminRamblesPage()),
          routes: [
            GoRoute(
              path: "nouvelle-balade",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const AddRamblePage()),
            ),
            GoRoute(
              path: "modifier-balade/:id",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                context: context,
                state: state,
                child: EditRamblePage(id: state.pathParameters['id'] ?? ''),
              ),
            ),
            GoRoute(
              path: "balade/:id",
              pageBuilder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                final child = id == null ? const Scaffold(body: Center(child: Text('ID de balade invalide'))) : AdminRambleDetailsPage(rambleId: id);
                return _buildPageWithDefaultTransition(context: context, state: state, child: child);
              },
            ),
          ],
        ),
        GoRoute(
          path: "/admin/guides",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const AdminGuidesPage()),
        ),
        GoRoute(
          path: "/admin/reservations",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const AdminReservationsPage()),
        ),
        GoRoute(
          path: "/admin/mon-profil",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const GuideProfilePage()),
          routes: [
            GoRoute(
              path: "bons-cadeaux",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const OwedGiftVouchersPage()),
            ),
          ],
        ),
        GoRoute(
          path: "/admin/bons-cadeaux",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const ManagedGiftVouchersPage()),
          routes: [
            GoRoute(
              path: "offrir",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const OfferGiftVoucherPage()),
            ),
            GoRoute(
              path: "reversements",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const PayoutsPage()),
              routes: [
                GoRoute(
                  path: "nouveau",
                  pageBuilder: (context, state) {
                    final collectorId = int.tryParse(state.uri.queryParameters['collecteur'] ?? '');
                    final guideId = int.tryParse(state.uri.queryParameters['guide'] ?? '');
                    final child = collectorId == null || guideId == null
                        ? const Scaffold(body: Center(child: Text('Reversement introuvable')))
                        : NewPayoutPage(collectorId: collectorId, guideId: guideId);
                    return _buildPageWithDefaultTransition(context: context, state: state, child: child);
                  },
                ),
              ],
            ),
            GoRoute(
              path: ":id",
              pageBuilder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                final child = id == null ? const Scaffold(body: Center(child: Text('Bon cadeau introuvable'))) : ManagedGiftVoucherPage(id: id);
                return _buildPageWithDefaultTransition(context: context, state: state, child: child);
              },
            ),
          ],
        ),
        GoRoute(
          path: "/admin/parametres",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const AdminSettingsPage()),
        ),
      ],
    ),
  ],
);

// Placeholder pages, out of the navigation until they are built
class _AccountPage extends StatelessWidget {
  const _AccountPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(child: Text("Mon Compte - À venir")),
    );
  }
}

class _HelpPage extends StatelessWidget {
  const _HelpPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(child: Text("Aide - À venir")),
    );
  }
}
