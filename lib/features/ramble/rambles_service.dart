import 'dart:convert';

import 'package:balade/core/constants.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:http/http.dart' as http;

/// The balade asked for does not exist, or is not published: the API answered 404. Any other failure, such as an
/// unreachable server, is another exception.
class RambleNotFound implements Exception {
  const RambleNotFound(this.id);

  final int id;

  @override
  String toString() => 'RambleNotFound($id)';
}

/// What to tell when a balade could not be loaded: missing only when the API said so, else the server is unreachable.
String rambleLoadErrorMessage(Object error) =>
    error is RambleNotFound ? 'Cette balade est introuvable.' : 'Impossible de joindre le serveur. Réessayez dans un instant.';

class RamblesService {
  RamblesService._();

  final String serviceBaseUrl = '$kApiBaseUrl/rambles';

  static final RamblesService instance = RamblesService._();

  Future<List<Ramble>> fetchRambles({
    String? search,
    String? type,
    String? difficulty,
    String? location,
    String? zone,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? guideId,
    bool? isCancelled,
    bool includeUnpublished = false,
    String? authorization,
  }) async {
    Map<String, String> queryParameters = {};

    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }
    if (type != null && type.isNotEmpty) {
      queryParameters['type'] = type;
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      queryParameters['difficulty'] = difficulty;
    }
    if (location != null && location.isNotEmpty) {
      queryParameters['location'] = location;
    }
    if (zone != null && zone.isNotEmpty) {
      queryParameters['zone'] = zone;
    }
    if (dateFrom != null) {
      queryParameters['date_from'] = dateFrom.toUtc().toIso8601String();
    }
    if (dateTo != null) {
      queryParameters['date_to'] = dateTo.toUtc().toIso8601String();
    }
    if (guideId != null) {
      queryParameters['guide_id'] = guideId.toString();
    }
    if (isCancelled != null) {
      queryParameters['is_cancelled'] = isCancelled.toString();
    }
    if (includeUnpublished) {
      queryParameters['include_unpublished'] = 'true';
    }

    final Uri uri = Uri.parse(serviceBaseUrl).replace(queryParameters: queryParameters);
    final http.Response response = await http.get(uri, headers: {'Content-Type': 'application/json', if (authorization != null) 'Authorization': "Bearer $authorization"});

    if (response.statusCode != 200) {
      throw Exception('Failed to load rambles: ${response.body}');
    }

    final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
    return jsonList.map((json) => Ramble.fromJson(json as Map<String, Object?>)).toList();
  }

  Future<Ramble> fetchRamble(int id, {bool includeUnpublished = false, String? authorization}) async {
    final queryParameters = <String, String>{};
    if (includeUnpublished) {
      queryParameters['include_unpublished'] = 'true';
    }

    final Uri uri = Uri.parse('$serviceBaseUrl/$id').replace(queryParameters: queryParameters);
    final http.Response response = await http.get(uri, headers: {'Content-Type': 'application/json', if (authorization != null) 'Authorization': "Bearer $authorization"});

    if (response.statusCode == 404) throw RambleNotFound(id);
    if (response.statusCode != 200) {
      throw Exception('Failed to load ramble: ${response.body}');
    }

    return Ramble.fromJson(jsonDecode(response.body) as Map<String, Object?>);
  }

  Future<int> createRamble(Map<String, Object?> data, {required String authorization}) async {
    final http.Response response = await http.post(
      Uri.parse(serviceBaseUrl),
      headers: {'Content-Type': 'application/json', 'Authorization': "Bearer $authorization"},
      body: jsonEncode(data),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create ramble: ${response.body}');
    }

    return jsonDecode(response.body)['id'] as int;
  }

  Future<void> updateRamble(int id, Map<String, Object?> data, {required String authorization}) async {
    final Uri uri = Uri.parse('$serviceBaseUrl/$id');
    final http.Response response = await http.put(uri, headers: {'Content-Type': 'application/json', 'Authorization': "Bearer $authorization"}, body: jsonEncode(data));

    if (response.statusCode != 200) {
      throw Exception('Failed to update ramble: ${response.body}');
    }
  }

  Future<Ramble> cancelRamble(int id, String reason, {required String authorization}) async {
    final Uri uri = Uri.parse('$serviceBaseUrl/$id/cancel');
    final http.Response response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json', 'Authorization': "Bearer $authorization"},
      body: jsonEncode({'reason': reason}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to cancel ramble: ${response.body}');
    }

    return Ramble.fromJson(jsonDecode(response.body) as Map<String, Object?>);
  }

  Future<Ramble> duplicateRamble(
    int id, {
    DateTime? date,
    String? title,
    required String authorization,
  }) async {
    final body = <String, dynamic>{};
    if (date != null) body['date'] = date.toUtc().toIso8601String();
    if (title != null) body['title'] = title;

    final response = await http.post(
      Uri.parse('$serviceBaseUrl/$id/duplicate'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authorization',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to duplicate ramble: ${response.body}');
    }

    return Ramble.fromJson(jsonDecode(response.body) as Map<String, Object?>);
  }
}
