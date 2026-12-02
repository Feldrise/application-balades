import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// The contact address of the association, given in the menu and the footer.
const contactEmail = 'contact@baladeecologique.com';

/// The Instagram account of the association.
final instagramUrl = Uri.parse('https://www.instagram.com/balade_ecologique/');

/// Where the entry of the Espace guide leads: the Espace guide itself goes through the login when signed out.
const espaceGuideRoute = '/admin';

/// The label of the entry of the Espace guide in the menu and the footer: « Administration » for an administrator,
/// « Vous êtes guide ? Espace guide » for everybody else, signed in or not.
String espaceGuideLabel(WidgetRef ref) => isAdministrator(ref) ? 'Administration' : 'Vous êtes guide ? Espace guide';

bool isAdministrator(WidgetRef ref) => ref.watch(permissionProvider)?.isAdmin() ?? false;

bool isSignedIn(WidgetRef ref) => ref.watch(authenticationProvider) != null;

/// Whether [path] is in the section of [route], e.g. a balade page belongs to « Balades ».
bool isInSection(String path, String route) => route == '/' ? path == '/' : path == route || path.startsWith('$route/');

/// Writes to the association.
Future<void> writeToContact() => launchUrl(Uri(scheme: 'mailto', path: contactEmail)).catchError((_) => false);

/// Opens [url] outside the app.
Future<void> openExternal(Uri url) => launchUrl(url, mode: LaunchMode.externalApplication).catchError((_) => false);
