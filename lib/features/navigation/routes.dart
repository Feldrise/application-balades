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
import 'package:balade/features/gift_vouchers/gift_voucher_balance_page.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_payment_page.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_purchase.dart';
import 'package:balade/features/gift_vouchers/gift_voucher_purchase_page.dart';
import 'package:balade/features/gift_vouchers/management/managed_gift_voucher_page.dart';
import 'package:balade/features/gift_vouchers/management/managed_gift_vouchers_page.dart';
import 'package:balade/features/gift_vouchers/management/new_payout_page.dart';
import 'package:balade/features/gift_vouchers/management/offer_gift_voucher_page.dart';
import 'package:balade/features/gift_vouchers/management/payouts_page.dart';
import 'package:balade/features/gift_vouchers/owed_gift_vouchers_page.dart';
import 'package:balade/features/home/home_page.dart';
import 'package:balade/features/navigation/not_found_page.dart';
import 'package:balade/features/navigation/public/public_shell.dart';
import 'package:balade/features/ramble/add_ramble_page/add_ramble_page.dart';
import 'package:balade/features/ramble/edit_ramble_page/edit_ramble_page.dart';
import 'package:balade/features/ramble/public_ramble_details_page/public_ramble_details_page.dart';
import 'package:balade/features/ramble/public_rambles_page/public_rambles_page.dart';
import 'package:balade/features/reservations/confirm_reservation_page.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_booked_page.dart';
import 'package:balade/features/reservations/reservation_details_page.dart';
import 'package:balade/features/reservations/reservation_paid_page.dart';
import 'package:balade/features/reservations/reservation_payment_page.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/reserve_ramble_page.dart';
import 'package:balade/features/reservations/user_reservations_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Between the pages of the public site, a fade on the web; on Android and iOS, the platform's own transition, which keeps the edge swipe back
/// of iOS and the predictive back of Android.
Page<dynamic> _buildPageWithDefaultTransition<T>({required BuildContext context, required GoRouterState state, required Widget child}) {
  if (!kIsWeb) return MaterialPage<T>(key: state.pageKey, child: child);
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: _fade,
  );
}

/// The pages of the management area keep the fade on every platform: the change of transitions is limited to the
/// public site.
Page<dynamic> _buildManagementPage<T>({required BuildContext context, required GoRouterState state, required Widget child}) => CustomTransitionPage<T>(
  key: state.pageKey,
  child: child,
  transitionsBuilder: _fade,
);

Widget _fade(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
    FadeTransition(opacity: CurveTween(curve: Curves.easeInOutCirc).animate(animation), child: child);

/// The management area, opened signed out, goes through the single login screen and comes back to the page asked.
String? _loginBeforeManagementArea(BuildContext context, GoRouterState state) {
  final path = state.uri.path;
  if (path != '/admin' && !path.startsWith('/admin/')) return null;
  if (ProviderScope.containerOf(context, listen: false).read(authenticationProvider) != null) return null;
  return Uri(path: '/connexion', queryParameters: {'redirection': state.uri.toString()}).toString();
}

/// The purchase of a gift voucher under way.
GiftVoucherPurchase _giftVoucherPurchase(BuildContext context) => ProviderScope.containerOf(context, listen: false).read(giftVoucherPurchaseProvider);

/// The routes of the app. [refreshListenable] re-runs the redirections, e.g. on login and logout.
GoRouter router(AuthedUser? loggedUser, {String initialLocation = '/', Listenable? refreshListenable}) => GoRouter(
  initialLocation: initialLocation,
  refreshListenable: refreshListenable,
  redirect: _loginBeforeManagementArea,
  errorBuilder: (context, state) => PublicShell(path: state.uri.path, child: const NotFoundPage()),
  routes: [
    ShellRoute(
      builder: (context, state, child) => PublicShell(
        path: state.uri.path,
        child: LoadingOverlay(child: child),
      ),
      routes: [
        GoRoute(
          path: "/",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const HomePage()),
        ),
        GoRoute(
          path: "/balades",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const PublicRamblesPage()),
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
                  child: PublicRambleDetailsPage(rambleId: id),
                );
              },
              routes: [
                GoRoute(
                  path: "reserver",
                  pageBuilder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    final child = id == null ? const Scaffold(body: Center(child: Text('ID de balade invalide'))) : ReserveRamblePage(rambleId: id);
                    return _buildPageWithDefaultTransition(context: context, state: state, child: child);
                  },
                ),
                GoRoute(
                  path: "reservee",
                  // The reservation saved comes with the navigation: without it (page reloaded), back to the balade
                  redirect: (context, state) => state.extra is Reservation ? null : '/balades/${state.pathParameters['id']}',
                  pageBuilder: (context, state) => _buildPageWithDefaultTransition(
                    context: context,
                    state: state,
                    child: ReservationBookedPage(reservation: state.extra! as Reservation),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: "/mes-reservations",
          pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const UserReservationsPage()),
          routes: [
            GoRoute(
              path: ":id",
              pageBuilder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                final child = id == null ? const Scaffold(body: Center(child: Text('ID de réservation invalide'))) : ReservationDetailsPage(reservationId: id);
                return _buildPageWithDefaultTransition(context: context, state: state, child: child);
              },
              routes: [
                GoRoute(
                  path: "confirmer",
                  pageBuilder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    final child = id == null
                        ? const Scaffold(body: Center(child: Text('ID de réservation invalide')))
                        : ConfirmReservationPage(reservationId: id);
                    return _buildPageWithDefaultTransition(context: context, state: state, child: child);
                  },
                ),
                GoRoute(
                  path: "payee",
                  pageBuilder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    final payment = state.extra is PaymentMade ? state.extra as PaymentMade : null;
                    final child = id == null
                        ? const Scaffold(body: Center(child: Text('ID de réservation invalide')))
                        : ReservationPaidPage(reservationId: id, payment: payment);
                    return _buildPageWithDefaultTransition(context: context, state: state, child: child);
                  },
                ),
                GoRoute(
                  path: "paiement",
                  pageBuilder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    final payment = state.extra is PaymentToMake ? state.extra as PaymentToMake : null;
                    final child = id == null
                        ? const Scaffold(body: Center(child: Text('ID de réservation invalide')))
                        : ReservationPaymentPage(reservationId: id, payment: payment);
                    return _buildPageWithDefaultTransition(context: context, state: state, child: child);
                  },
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
            child: GiftVoucherPurchasePage(
              tariff: double.tryParse(state.uri.queryParameters['montant'] ?? ''),
              rambleId: int.tryParse(state.uri.queryParameters['balade'] ?? ''),
            ),
          ),
          routes: [
            GoRoute(
              path: "paiement",
              // Without a payment started (page reloaded, voucher paid or changed), back to the form
              redirect: (context, state) => _giftVoucherPurchase(context).payment == null ? '/bon-cadeau' : null,
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const GiftVoucherPaymentPage()),
            ),
            GoRoute(
              path: "merci",
              redirect: (context, state) => _giftVoucherPurchase(context).sentTo == null ? '/bon-cadeau' : null,
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: const GiftVoucherThanksPage()),
            ),
            GoRoute(
              path: "solde",
              pageBuilder: (context, state) => _buildPageWithDefaultTransition(context: context, state: state, child: GiftVoucherBalancePage(showNewsletter: state.uri.fragment == GiftVoucherBalancePage.newsletterAnchor)),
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
      ],
    ),
    // Management area: its own shell, separate from the public site
    ShellRoute(
      builder: (context, state, child) => LoadingOverlay(child: AdminShell(child: child)),
      routes: [
        GoRoute(
          path: "/admin",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const AdminRamblesPage()),
          routes: [
            GoRoute(
              path: "nouvelle-balade",
              pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const AddRamblePage()),
            ),
            GoRoute(
              path: "modifier-balade/:id",
              pageBuilder: (context, state) => _buildManagementPage(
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
                return _buildManagementPage(context: context, state: state, child: child);
              },
            ),
          ],
        ),
        GoRoute(
          path: "/admin/guides",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const AdminGuidesPage()),
        ),
        GoRoute(
          path: "/admin/reservations",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const AdminReservationsPage()),
        ),
        GoRoute(
          path: "/admin/mon-profil",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const GuideProfilePage()),
          routes: [
            GoRoute(
              path: "bons-cadeaux",
              pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const OwedGiftVouchersPage()),
            ),
          ],
        ),
        GoRoute(
          path: "/admin/bons-cadeaux",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const ManagedGiftVouchersPage()),
          routes: [
            GoRoute(
              path: "offrir",
              pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const OfferGiftVoucherPage()),
            ),
            GoRoute(
              path: "reversements",
              pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const PayoutsPage()),
              routes: [
                GoRoute(
                  path: "nouveau",
                  pageBuilder: (context, state) {
                    final collectorId = int.tryParse(state.uri.queryParameters['collecteur'] ?? '');
                    final guideId = int.tryParse(state.uri.queryParameters['guide'] ?? '');
                    final child = collectorId == null || guideId == null
                        ? const Scaffold(body: Center(child: Text('Reversement introuvable')))
                        : NewPayoutPage(collectorId: collectorId, guideId: guideId);
                    return _buildManagementPage(context: context, state: state, child: child);
                  },
                ),
              ],
            ),
            GoRoute(
              path: ":id",
              pageBuilder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                final child = id == null ? const Scaffold(body: Center(child: Text('Bon cadeau introuvable'))) : ManagedGiftVoucherPage(id: id);
                return _buildManagementPage(context: context, state: state, child: child);
              },
            ),
          ],
        ),
        GoRoute(
          path: "/admin/parametres",
          pageBuilder: (context, state) => _buildManagementPage(context: context, state: state, child: const AdminSettingsPage()),
        ),
      ],
    ),
  ],
);
