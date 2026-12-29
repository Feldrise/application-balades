import 'package:balade/themes/lucide_icons.dart';
import 'package:flutter/material.dart' show IconData;
import 'package:freezed_annotation/freezed_annotation.dart';

part 'guide.freezed.dart';
part 'guide.g.dart';

// Certification levels with labels
const Map<String, String> kCertificationLevelLabels = {
  'debutant': 'Débutant',
  'intermediaire': 'Intermédiaire',
  'avance': 'Avancé',
  'expert': 'Expert',
  'professionnel': 'Professionnel',
};

const Map<String, IconData> kCertificationLevelIcons = {
  'debutant': LucideIcons.graduationCap,
  'intermediaire': LucideIcons.starHalf,
  'avance': LucideIcons.star,
  'expert': LucideIcons.award,
  'professionnel': LucideIcons.badgeCheck,
};

@freezed
abstract class Guide with _$Guide {
  const factory Guide(
    int id, {
    @JsonKey(name: "first_name") required String firstName,
    @JsonKey(name: "last_name") required String lastName,
    required String email,
    String? phone,
    String? bio,
    String? experience,
    String? specialties,
    String? languages,
    @JsonKey(name: "certification_level") String? certificationLevel,
    String? avatar,
    @JsonKey(name: "is_active") required bool isActive,
    @JsonKey(name: "emergency_contact_name") String? emergencyContactName,
    @JsonKey(name: "emergency_contact_phone") String? emergencyContactPhone,
    // NEW PAYMENT FIELDS
    @JsonKey(name: "stripe_account_id") String? stripeAccountId,
    @JsonKey(name: "stripe_public_key") String? stripePublicKey,
    @JsonKey(name: "payment_enabled") @Default(false) bool paymentEnabled,
  }) = _Guide;

  factory Guide.fromJson(Map<String, Object?> json) => _$GuideFromJson(json);
}
