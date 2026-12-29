import 'package:balade/themes/valeurs.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/serializers.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ramble.freezed.dart';
part 'ramble.g.dart';

Map<String, IconData> rambleTypeIcons = {
  'champignons': LucideIcons.treePine,
  'oiseaux': LucideIcons.bird,
  'plantes': LucideIcons.flower2,
  'faune': LucideIcons.pawPrint,
  'geologie': LucideIcons.mountain,
  'astronomie': LucideIcons.star,
  'botanique': LucideIcons.sprout,
  'decouverte': LucideIcons.compass,
};

Map<String, String> rambleTypeLabels = {
  'champignons': 'Champignons',
  'oiseaux': 'Oiseaux',
  'plantes': 'Plantes',
  'faune': 'Faune',
  'geologie': 'Géologie',
  'astronomie': 'Astronomie',
  'botanique': 'Botanique',
  'decouverte': 'Découverte',
};

Map<String, Color> rambleDifficultyColors = {'facile': Valeurs.couleurVert, 'modere': Valeurs.couleurAvertissement, 'difficile': Valeurs.couleurErreur};

Map<String, String> rambleDifficultyLabels = {'facile': 'Facile', 'modere': 'Modéré', 'difficile': 'Difficile'};

/// The zones a balade takes place in, as the API names them, with their labels. The API refuses any other value.
const Map<String, String> rambleZoneLabels = {'rennes': 'Rennes', 'broceliande': 'Brocéliande'};

enum PublicationMode { publishNow, draft, scheduled }

@freezed
abstract class Ramble with _$Ramble {
  const Ramble._();

  const factory Ramble(
    int id, {
    required String title,
    @JsonKey(name: 'is_cancelled') @Default(false) bool isCancelled,
    @JsonKey(name: 'cancellation_date') @DateSerializer() DateTime? cancellationDate,
    @JsonKey(name: 'cancellation_reason') String? cancellationReason,
    String? description,
    required String type,
    @DateSerializer() DateTime? date,
    String? location,
    // The zone of the balade (a key of [rambleZoneLabels]); always set by the API, absent from older fixtures
    String? zone,
    @JsonKey(name: 'meeting_point') String? meetingPoint,
    @JsonKey(name: 'meeting_latitude') double? meetingLatitude,
    @JsonKey(name: 'meeting_longitude') double? meetingLongitude,
    @JsonKey(name: 'max_participants') int? maxParticipants,
    @Default(<RamblePrice>[]) List<RamblePrice> prices,
    required String difficulty,
    @DurationSerializer() @JsonKey(name: 'estimated_duration') Duration? estimatedDuration,
    @JsonKey(name: 'equipment_needed') String? equipmentNeeded,
    String? prerequisites,
    @JsonKey(name: 'cover_image') String? coverImage,
    @JsonKey(name: 'additional_documents_url') String? additionalDocumentsUrl,
    @Default(<Guide>[]) List<Guide> guides,
    @JsonKey(name: 'places_left') int? placesLeft,
    // Capacity of the ramble, or a safeguard set by the API when it is unlimited
    @JsonKey(name: 'max_participants_per_reservation') @Default(1) int maxParticipantsPerReservation,
    // NEW PAYMENT FIELDS
    @JsonKey(name: 'payment_guide_id') int? paymentGuideId,
    @JsonKey(name: 'payment_enabled') @Default(false) bool paymentEnabled,
    @JsonKey(name: 'payment_required') @Default(false) bool paymentRequired,
    @JsonKey(name: 'payment_guide') Guide? paymentGuide,
    @JsonKey(name: 'published_at') @DateSerializer() DateTime? publishedAt,
  }) = _Ramble;

  factory Ramble.fromJson(Map<String, Object?> json) => _$RambleFromJson(json);

  bool get isPublished => publishedAt != null && !publishedAt!.isAfter(DateTime.now());

  bool get isDraft => publishedAt == null;

  bool get isScheduled => publishedAt != null && publishedAt!.isAfter(DateTime.now());

  /// « Rennes », « Brocéliande », or null when the zone is unknown.
  String? get zoneLabel => rambleZoneLabels[zone];
}

@freezed
abstract class RamblePrice with _$RamblePrice {
  const factory RamblePrice({required String label, required double amount}) = _RamblePrice;

  factory RamblePrice.fromJson(Map<String, Object?> json) => _$RamblePriceFromJson(json);
}
