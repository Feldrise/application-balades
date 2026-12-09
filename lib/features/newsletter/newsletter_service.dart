import 'dart:convert';

import 'package:balade/core/constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// A subscription to the newsletter refused by the API, with its machine-readable reason when it has one.
class NewsletterException implements Exception {
  const NewsletterException(this.message, {this.reason, this.statusCode});

  final String message;

  /// invalid_email, too_many_attempts or newsletter_unavailable.
  final String? reason;

  /// The HTTP status of the refusal, null when the API could not be reached.
  final int? statusCode;

  @override
  String toString() => message;
}

/// The subscriptions to the newsletter, through the API, which hands them to MailPoet on the showcase site.
class NewsletterService {
  NewsletterService({http.Client? client, String? baseUrl}) : _client = client ?? http.Client(), _serviceUrl = '${baseUrl ?? kApiBaseUrl}/newsletter';

  final http.Client _client;
  final String _serviceUrl;

  /// Subscribes [email], once confirmed from the email MailPoet sends it. An email subscribed already is no error.
  Future<void> subscribe(String email) async {
    final http.Response response;
    try {
      response = await _client.post(
        Uri.parse('$_serviceUrl/subscriptions'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
    } on Exception catch (e) {
      throw NewsletterException('The API could not be reached: $e');
    }
    if (response.statusCode == 202) return;

    Map<String, Object?> body = const {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, Object?>) body = decoded;
    } catch (_) {
      // Not a JSON error body: the status code tells enough.
    }
    throw NewsletterException(
      (body['error'] as String?) ?? 'Newsletter subscription failed (${response.statusCode})',
      reason: body['reason'] as String?,
      statusCode: response.statusCode,
    );
  }
}

final newsletterServiceProvider = Provider<NewsletterService>((ref) => NewsletterService());

/// The message told when the API refuses a subscription to the newsletter.
String newsletterErrorMessage(NewsletterException e) => switch (e.reason) {
  'invalid_email' => 'Cet email n\'est pas valide. Vérifiez votre saisie.',
  'too_many_attempts' => 'Trop d\'inscriptions depuis votre connexion. Réessayez dans une heure.',
  'newsletter_unavailable' => 'L\'inscription à la newsletter est momentanément indisponible. Réessayez un peu plus tard.',
  _ when e.statusCode == null => 'Impossible de joindre le serveur. Réessayez dans un instant.',
  _ => 'Une erreur est survenue. Réessayez dans un instant.',
};
