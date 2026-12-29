import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'presented_guides.freezed.dart';

/// How the site presents one of its guides: a portrait and words written in the app, taken from the showcase site.
@freezed
abstract class PresentedGuide with _$PresentedGuide {
  const factory PresentedGuide({
    /// The first and last names, as the site presents them.
    required String name,

    /// The portrait, an asset of the app.
    required String photo,

    /// The presentation of the guide, in one or two sentences.
    required String pitch,

    /// The specialities of the guide, shortest first.
    required List<String> topics,
  }) = _PresentedGuide;
}

/// The guides presented by the site, found by the identifier of their guide profile in the API. A new guide asks
/// for an update of the app; the others show their avatar and biography from the API.
const Map<int, PresentedGuide> presentedGuides = {
  // Vera Lorenzetti
  2: PresentedGuide(
    name: 'Vera Lorenzetti',
    photo: 'assets/images/guide-vera.webp',
    pitch: 'Écologue, secrétaire de la Société Mycologique de Rennes. Balades, ateliers et conférences sur les champignons, les plantes et l\'écologie.',
    topics: ['champignons', 'plantes', 'écologie'],
  ),
  // Valentin Legendre
  5: PresentedGuide(
    name: 'Valentin Legendre',
    photo: 'assets/images/guide-valentin.webp',
    pitch: 'Guide nature, ornithologue de cœur. Balades et animations pour petits et grands sur les oiseaux, les insectes, les amphibiens et les reptiles.',
    topics: ['oiseaux', 'insectes', 'amphibiens'],
  ),
  // Val Fortina
  6: PresentedGuide(
    name: 'Val Fortina',
    photo: 'assets/images/guide-val.webp',
    pitch: 'Installée au cœur de Brocéliande. Balades en français et en anglais sur l\'usage traditionnel des plantes, la botanique et les écosystèmes.',
    topics: ['usages des plantes', 'botanique', 'Brocéliande'],
  ),
};

/// « Champignons, plantes, écologie »: [topics] joined in one sentence-case line, without middle dots.
String topicsLine(List<String> topics) {
  final line = topics.join(', ');
  return line.isEmpty ? line : line[0].toUpperCase() + line.substring(1);
}

extension GuidePresentation on Guide {
  PresentedGuide? get presentation => presentedGuides[id];

  String get fullName => '$firstName $lastName';

  /// The first name, once the full one has been read; always « Val Fortina » in full, to tell her from Valentin.
  String get shortName => firstName == 'Val' ? fullName : firstName;

  /// The presentation written in the app, else the biography or the specialities given to the API.
  String get pitch => presentation?.pitch ?? (bio?.trim().isNotEmpty == true ? bio!.trim() : (specialties ?? '').trim());

  /// « Champignons, plantes, écologie », or the specialities given to the API.
  String get topics => presentation == null ? (specialties ?? '').trim() : topicsLine(presentation!.topics);
}
