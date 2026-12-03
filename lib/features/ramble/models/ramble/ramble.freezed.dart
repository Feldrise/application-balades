// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ramble.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Ramble {

 int get id; String get title;@JsonKey(name: 'is_cancelled') bool get isCancelled;@JsonKey(name: 'cancellation_date')@DateSerializer() DateTime? get cancellationDate;@JsonKey(name: 'cancellation_reason') String? get cancellationReason; String? get description; String get type;@DateSerializer() DateTime? get date; String? get location;// The zone of the balade (a key of [rambleZoneLabels]); always set by the API, absent from older fixtures
 String? get zone;@JsonKey(name: 'meeting_point') String? get meetingPoint;@JsonKey(name: 'meeting_latitude') double? get meetingLatitude;@JsonKey(name: 'meeting_longitude') double? get meetingLongitude;@JsonKey(name: 'max_participants') int? get maxParticipants; List<RamblePrice> get prices; String get difficulty;@DurationSerializer()@JsonKey(name: 'estimated_duration') Duration? get estimatedDuration;@JsonKey(name: 'equipment_needed') String? get equipmentNeeded; String? get prerequisites;@JsonKey(name: 'cover_image') String? get coverImage;@JsonKey(name: 'additional_documents_url') String? get additionalDocumentsUrl; List<Guide> get guides;@JsonKey(name: 'places_left') int? get placesLeft;// Capacity of the ramble, or a safeguard set by the API when it is unlimited
@JsonKey(name: 'max_participants_per_reservation') int get maxParticipantsPerReservation;// NEW PAYMENT FIELDS
@JsonKey(name: 'payment_guide_id') int? get paymentGuideId;@JsonKey(name: 'payment_enabled') bool get paymentEnabled;@JsonKey(name: 'payment_required') bool get paymentRequired;@JsonKey(name: 'payment_guide') Guide? get paymentGuide;@JsonKey(name: 'published_at')@DateSerializer() DateTime? get publishedAt;
/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RambleCopyWith<Ramble> get copyWith => _$RambleCopyWithImpl<Ramble>(this as Ramble, _$identity);

  /// Serializes this Ramble to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ramble&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isCancelled, isCancelled) || other.isCancelled == isCancelled)&&(identical(other.cancellationDate, cancellationDate) || other.cancellationDate == cancellationDate)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.meetingPoint, meetingPoint) || other.meetingPoint == meetingPoint)&&(identical(other.meetingLatitude, meetingLatitude) || other.meetingLatitude == meetingLatitude)&&(identical(other.meetingLongitude, meetingLongitude) || other.meetingLongitude == meetingLongitude)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&const DeepCollectionEquality().equals(other.prices, prices)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedDuration, estimatedDuration) || other.estimatedDuration == estimatedDuration)&&(identical(other.equipmentNeeded, equipmentNeeded) || other.equipmentNeeded == equipmentNeeded)&&(identical(other.prerequisites, prerequisites) || other.prerequisites == prerequisites)&&(identical(other.coverImage, coverImage) || other.coverImage == coverImage)&&(identical(other.additionalDocumentsUrl, additionalDocumentsUrl) || other.additionalDocumentsUrl == additionalDocumentsUrl)&&const DeepCollectionEquality().equals(other.guides, guides)&&(identical(other.placesLeft, placesLeft) || other.placesLeft == placesLeft)&&(identical(other.maxParticipantsPerReservation, maxParticipantsPerReservation) || other.maxParticipantsPerReservation == maxParticipantsPerReservation)&&(identical(other.paymentGuideId, paymentGuideId) || other.paymentGuideId == paymentGuideId)&&(identical(other.paymentEnabled, paymentEnabled) || other.paymentEnabled == paymentEnabled)&&(identical(other.paymentRequired, paymentRequired) || other.paymentRequired == paymentRequired)&&(identical(other.paymentGuide, paymentGuide) || other.paymentGuide == paymentGuide)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,isCancelled,cancellationDate,cancellationReason,description,type,date,location,zone,meetingPoint,meetingLatitude,meetingLongitude,maxParticipants,const DeepCollectionEquality().hash(prices),difficulty,estimatedDuration,equipmentNeeded,prerequisites,coverImage,additionalDocumentsUrl,const DeepCollectionEquality().hash(guides),placesLeft,maxParticipantsPerReservation,paymentGuideId,paymentEnabled,paymentRequired,paymentGuide,publishedAt]);

@override
String toString() {
  return 'Ramble(id: $id, title: $title, isCancelled: $isCancelled, cancellationDate: $cancellationDate, cancellationReason: $cancellationReason, description: $description, type: $type, date: $date, location: $location, zone: $zone, meetingPoint: $meetingPoint, meetingLatitude: $meetingLatitude, meetingLongitude: $meetingLongitude, maxParticipants: $maxParticipants, prices: $prices, difficulty: $difficulty, estimatedDuration: $estimatedDuration, equipmentNeeded: $equipmentNeeded, prerequisites: $prerequisites, coverImage: $coverImage, additionalDocumentsUrl: $additionalDocumentsUrl, guides: $guides, placesLeft: $placesLeft, maxParticipantsPerReservation: $maxParticipantsPerReservation, paymentGuideId: $paymentGuideId, paymentEnabled: $paymentEnabled, paymentRequired: $paymentRequired, paymentGuide: $paymentGuide, publishedAt: $publishedAt)';
}


}

/// @nodoc
abstract mixin class $RambleCopyWith<$Res>  {
  factory $RambleCopyWith(Ramble value, $Res Function(Ramble) _then) = _$RambleCopyWithImpl;
@useResult
$Res call({
 int id, String title,@JsonKey(name: 'is_cancelled') bool isCancelled,@JsonKey(name: 'cancellation_date')@DateSerializer() DateTime? cancellationDate,@JsonKey(name: 'cancellation_reason') String? cancellationReason, String? description, String type,@DateSerializer() DateTime? date, String? location, String? zone,@JsonKey(name: 'meeting_point') String? meetingPoint,@JsonKey(name: 'meeting_latitude') double? meetingLatitude,@JsonKey(name: 'meeting_longitude') double? meetingLongitude,@JsonKey(name: 'max_participants') int? maxParticipants, List<RamblePrice> prices, String difficulty,@DurationSerializer()@JsonKey(name: 'estimated_duration') Duration? estimatedDuration,@JsonKey(name: 'equipment_needed') String? equipmentNeeded, String? prerequisites,@JsonKey(name: 'cover_image') String? coverImage,@JsonKey(name: 'additional_documents_url') String? additionalDocumentsUrl, List<Guide> guides,@JsonKey(name: 'places_left') int? placesLeft,@JsonKey(name: 'max_participants_per_reservation') int maxParticipantsPerReservation,@JsonKey(name: 'payment_guide_id') int? paymentGuideId,@JsonKey(name: 'payment_enabled') bool paymentEnabled,@JsonKey(name: 'payment_required') bool paymentRequired,@JsonKey(name: 'payment_guide') Guide? paymentGuide,@JsonKey(name: 'published_at')@DateSerializer() DateTime? publishedAt
});


$GuideCopyWith<$Res>? get paymentGuide;

}
/// @nodoc
class _$RambleCopyWithImpl<$Res>
    implements $RambleCopyWith<$Res> {
  _$RambleCopyWithImpl(this._self, this._then);

  final Ramble _self;
  final $Res Function(Ramble) _then;

/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? isCancelled = null,Object? cancellationDate = freezed,Object? cancellationReason = freezed,Object? description = freezed,Object? type = null,Object? date = freezed,Object? location = freezed,Object? zone = freezed,Object? meetingPoint = freezed,Object? meetingLatitude = freezed,Object? meetingLongitude = freezed,Object? maxParticipants = freezed,Object? prices = null,Object? difficulty = null,Object? estimatedDuration = freezed,Object? equipmentNeeded = freezed,Object? prerequisites = freezed,Object? coverImage = freezed,Object? additionalDocumentsUrl = freezed,Object? guides = null,Object? placesLeft = freezed,Object? maxParticipantsPerReservation = null,Object? paymentGuideId = freezed,Object? paymentEnabled = null,Object? paymentRequired = null,Object? paymentGuide = freezed,Object? publishedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isCancelled: null == isCancelled ? _self.isCancelled : isCancelled // ignore: cast_nullable_to_non_nullable
as bool,cancellationDate: freezed == cancellationDate ? _self.cancellationDate : cancellationDate // ignore: cast_nullable_to_non_nullable
as DateTime?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as String?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as String?,meetingLatitude: freezed == meetingLatitude ? _self.meetingLatitude : meetingLatitude // ignore: cast_nullable_to_non_nullable
as double?,meetingLongitude: freezed == meetingLongitude ? _self.meetingLongitude : meetingLongitude // ignore: cast_nullable_to_non_nullable
as double?,maxParticipants: freezed == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int?,prices: null == prices ? _self.prices : prices // ignore: cast_nullable_to_non_nullable
as List<RamblePrice>,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedDuration: freezed == estimatedDuration ? _self.estimatedDuration : estimatedDuration // ignore: cast_nullable_to_non_nullable
as Duration?,equipmentNeeded: freezed == equipmentNeeded ? _self.equipmentNeeded : equipmentNeeded // ignore: cast_nullable_to_non_nullable
as String?,prerequisites: freezed == prerequisites ? _self.prerequisites : prerequisites // ignore: cast_nullable_to_non_nullable
as String?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as String?,additionalDocumentsUrl: freezed == additionalDocumentsUrl ? _self.additionalDocumentsUrl : additionalDocumentsUrl // ignore: cast_nullable_to_non_nullable
as String?,guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as List<Guide>,placesLeft: freezed == placesLeft ? _self.placesLeft : placesLeft // ignore: cast_nullable_to_non_nullable
as int?,maxParticipantsPerReservation: null == maxParticipantsPerReservation ? _self.maxParticipantsPerReservation : maxParticipantsPerReservation // ignore: cast_nullable_to_non_nullable
as int,paymentGuideId: freezed == paymentGuideId ? _self.paymentGuideId : paymentGuideId // ignore: cast_nullable_to_non_nullable
as int?,paymentEnabled: null == paymentEnabled ? _self.paymentEnabled : paymentEnabled // ignore: cast_nullable_to_non_nullable
as bool,paymentRequired: null == paymentRequired ? _self.paymentRequired : paymentRequired // ignore: cast_nullable_to_non_nullable
as bool,paymentGuide: freezed == paymentGuide ? _self.paymentGuide : paymentGuide // ignore: cast_nullable_to_non_nullable
as Guide?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GuideCopyWith<$Res>? get paymentGuide {
    if (_self.paymentGuide == null) {
    return null;
  }

  return $GuideCopyWith<$Res>(_self.paymentGuide!, (value) {
    return _then(_self.copyWith(paymentGuide: value));
  });
}
}


/// Adds pattern-matching-related methods to [Ramble].
extension RamblePatterns on Ramble {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ramble value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ramble() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ramble value)  $default,){
final _that = this;
switch (_that) {
case _Ramble():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ramble value)?  $default,){
final _that = this;
switch (_that) {
case _Ramble() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title, @JsonKey(name: 'is_cancelled')  bool isCancelled, @JsonKey(name: 'cancellation_date')@DateSerializer()  DateTime? cancellationDate, @JsonKey(name: 'cancellation_reason')  String? cancellationReason,  String? description,  String type, @DateSerializer()  DateTime? date,  String? location,  String? zone, @JsonKey(name: 'meeting_point')  String? meetingPoint, @JsonKey(name: 'meeting_latitude')  double? meetingLatitude, @JsonKey(name: 'meeting_longitude')  double? meetingLongitude, @JsonKey(name: 'max_participants')  int? maxParticipants,  List<RamblePrice> prices,  String difficulty, @DurationSerializer()@JsonKey(name: 'estimated_duration')  Duration? estimatedDuration, @JsonKey(name: 'equipment_needed')  String? equipmentNeeded,  String? prerequisites, @JsonKey(name: 'cover_image')  String? coverImage, @JsonKey(name: 'additional_documents_url')  String? additionalDocumentsUrl,  List<Guide> guides, @JsonKey(name: 'places_left')  int? placesLeft, @JsonKey(name: 'max_participants_per_reservation')  int maxParticipantsPerReservation, @JsonKey(name: 'payment_guide_id')  int? paymentGuideId, @JsonKey(name: 'payment_enabled')  bool paymentEnabled, @JsonKey(name: 'payment_required')  bool paymentRequired, @JsonKey(name: 'payment_guide')  Guide? paymentGuide, @JsonKey(name: 'published_at')@DateSerializer()  DateTime? publishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ramble() when $default != null:
return $default(_that.id,_that.title,_that.isCancelled,_that.cancellationDate,_that.cancellationReason,_that.description,_that.type,_that.date,_that.location,_that.zone,_that.meetingPoint,_that.meetingLatitude,_that.meetingLongitude,_that.maxParticipants,_that.prices,_that.difficulty,_that.estimatedDuration,_that.equipmentNeeded,_that.prerequisites,_that.coverImage,_that.additionalDocumentsUrl,_that.guides,_that.placesLeft,_that.maxParticipantsPerReservation,_that.paymentGuideId,_that.paymentEnabled,_that.paymentRequired,_that.paymentGuide,_that.publishedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title, @JsonKey(name: 'is_cancelled')  bool isCancelled, @JsonKey(name: 'cancellation_date')@DateSerializer()  DateTime? cancellationDate, @JsonKey(name: 'cancellation_reason')  String? cancellationReason,  String? description,  String type, @DateSerializer()  DateTime? date,  String? location,  String? zone, @JsonKey(name: 'meeting_point')  String? meetingPoint, @JsonKey(name: 'meeting_latitude')  double? meetingLatitude, @JsonKey(name: 'meeting_longitude')  double? meetingLongitude, @JsonKey(name: 'max_participants')  int? maxParticipants,  List<RamblePrice> prices,  String difficulty, @DurationSerializer()@JsonKey(name: 'estimated_duration')  Duration? estimatedDuration, @JsonKey(name: 'equipment_needed')  String? equipmentNeeded,  String? prerequisites, @JsonKey(name: 'cover_image')  String? coverImage, @JsonKey(name: 'additional_documents_url')  String? additionalDocumentsUrl,  List<Guide> guides, @JsonKey(name: 'places_left')  int? placesLeft, @JsonKey(name: 'max_participants_per_reservation')  int maxParticipantsPerReservation, @JsonKey(name: 'payment_guide_id')  int? paymentGuideId, @JsonKey(name: 'payment_enabled')  bool paymentEnabled, @JsonKey(name: 'payment_required')  bool paymentRequired, @JsonKey(name: 'payment_guide')  Guide? paymentGuide, @JsonKey(name: 'published_at')@DateSerializer()  DateTime? publishedAt)  $default,) {final _that = this;
switch (_that) {
case _Ramble():
return $default(_that.id,_that.title,_that.isCancelled,_that.cancellationDate,_that.cancellationReason,_that.description,_that.type,_that.date,_that.location,_that.zone,_that.meetingPoint,_that.meetingLatitude,_that.meetingLongitude,_that.maxParticipants,_that.prices,_that.difficulty,_that.estimatedDuration,_that.equipmentNeeded,_that.prerequisites,_that.coverImage,_that.additionalDocumentsUrl,_that.guides,_that.placesLeft,_that.maxParticipantsPerReservation,_that.paymentGuideId,_that.paymentEnabled,_that.paymentRequired,_that.paymentGuide,_that.publishedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title, @JsonKey(name: 'is_cancelled')  bool isCancelled, @JsonKey(name: 'cancellation_date')@DateSerializer()  DateTime? cancellationDate, @JsonKey(name: 'cancellation_reason')  String? cancellationReason,  String? description,  String type, @DateSerializer()  DateTime? date,  String? location,  String? zone, @JsonKey(name: 'meeting_point')  String? meetingPoint, @JsonKey(name: 'meeting_latitude')  double? meetingLatitude, @JsonKey(name: 'meeting_longitude')  double? meetingLongitude, @JsonKey(name: 'max_participants')  int? maxParticipants,  List<RamblePrice> prices,  String difficulty, @DurationSerializer()@JsonKey(name: 'estimated_duration')  Duration? estimatedDuration, @JsonKey(name: 'equipment_needed')  String? equipmentNeeded,  String? prerequisites, @JsonKey(name: 'cover_image')  String? coverImage, @JsonKey(name: 'additional_documents_url')  String? additionalDocumentsUrl,  List<Guide> guides, @JsonKey(name: 'places_left')  int? placesLeft, @JsonKey(name: 'max_participants_per_reservation')  int maxParticipantsPerReservation, @JsonKey(name: 'payment_guide_id')  int? paymentGuideId, @JsonKey(name: 'payment_enabled')  bool paymentEnabled, @JsonKey(name: 'payment_required')  bool paymentRequired, @JsonKey(name: 'payment_guide')  Guide? paymentGuide, @JsonKey(name: 'published_at')@DateSerializer()  DateTime? publishedAt)?  $default,) {final _that = this;
switch (_that) {
case _Ramble() when $default != null:
return $default(_that.id,_that.title,_that.isCancelled,_that.cancellationDate,_that.cancellationReason,_that.description,_that.type,_that.date,_that.location,_that.zone,_that.meetingPoint,_that.meetingLatitude,_that.meetingLongitude,_that.maxParticipants,_that.prices,_that.difficulty,_that.estimatedDuration,_that.equipmentNeeded,_that.prerequisites,_that.coverImage,_that.additionalDocumentsUrl,_that.guides,_that.placesLeft,_that.maxParticipantsPerReservation,_that.paymentGuideId,_that.paymentEnabled,_that.paymentRequired,_that.paymentGuide,_that.publishedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Ramble extends Ramble {
  const _Ramble(this.id, {required this.title, @JsonKey(name: 'is_cancelled') this.isCancelled = false, @JsonKey(name: 'cancellation_date')@DateSerializer() this.cancellationDate, @JsonKey(name: 'cancellation_reason') this.cancellationReason, this.description, required this.type, @DateSerializer() this.date, this.location, this.zone, @JsonKey(name: 'meeting_point') this.meetingPoint, @JsonKey(name: 'meeting_latitude') this.meetingLatitude, @JsonKey(name: 'meeting_longitude') this.meetingLongitude, @JsonKey(name: 'max_participants') this.maxParticipants, final  List<RamblePrice> prices = const <RamblePrice>[], required this.difficulty, @DurationSerializer()@JsonKey(name: 'estimated_duration') this.estimatedDuration, @JsonKey(name: 'equipment_needed') this.equipmentNeeded, this.prerequisites, @JsonKey(name: 'cover_image') this.coverImage, @JsonKey(name: 'additional_documents_url') this.additionalDocumentsUrl, final  List<Guide> guides = const <Guide>[], @JsonKey(name: 'places_left') this.placesLeft, @JsonKey(name: 'max_participants_per_reservation') this.maxParticipantsPerReservation = 1, @JsonKey(name: 'payment_guide_id') this.paymentGuideId, @JsonKey(name: 'payment_enabled') this.paymentEnabled = false, @JsonKey(name: 'payment_required') this.paymentRequired = false, @JsonKey(name: 'payment_guide') this.paymentGuide, @JsonKey(name: 'published_at')@DateSerializer() this.publishedAt}): _prices = prices,_guides = guides,super._();
  factory _Ramble.fromJson(Map<String, dynamic> json) => _$RambleFromJson(json);

@override final  int id;
@override final  String title;
@override@JsonKey(name: 'is_cancelled') final  bool isCancelled;
@override@JsonKey(name: 'cancellation_date')@DateSerializer() final  DateTime? cancellationDate;
@override@JsonKey(name: 'cancellation_reason') final  String? cancellationReason;
@override final  String? description;
@override final  String type;
@override@DateSerializer() final  DateTime? date;
@override final  String? location;
// The zone of the balade (a key of [rambleZoneLabels]); always set by the API, absent from older fixtures
@override final  String? zone;
@override@JsonKey(name: 'meeting_point') final  String? meetingPoint;
@override@JsonKey(name: 'meeting_latitude') final  double? meetingLatitude;
@override@JsonKey(name: 'meeting_longitude') final  double? meetingLongitude;
@override@JsonKey(name: 'max_participants') final  int? maxParticipants;
 final  List<RamblePrice> _prices;
@override@JsonKey() List<RamblePrice> get prices {
  if (_prices is EqualUnmodifiableListView) return _prices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prices);
}

@override final  String difficulty;
@override@DurationSerializer()@JsonKey(name: 'estimated_duration') final  Duration? estimatedDuration;
@override@JsonKey(name: 'equipment_needed') final  String? equipmentNeeded;
@override final  String? prerequisites;
@override@JsonKey(name: 'cover_image') final  String? coverImage;
@override@JsonKey(name: 'additional_documents_url') final  String? additionalDocumentsUrl;
 final  List<Guide> _guides;
@override@JsonKey() List<Guide> get guides {
  if (_guides is EqualUnmodifiableListView) return _guides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_guides);
}

@override@JsonKey(name: 'places_left') final  int? placesLeft;
// Capacity of the ramble, or a safeguard set by the API when it is unlimited
@override@JsonKey(name: 'max_participants_per_reservation') final  int maxParticipantsPerReservation;
// NEW PAYMENT FIELDS
@override@JsonKey(name: 'payment_guide_id') final  int? paymentGuideId;
@override@JsonKey(name: 'payment_enabled') final  bool paymentEnabled;
@override@JsonKey(name: 'payment_required') final  bool paymentRequired;
@override@JsonKey(name: 'payment_guide') final  Guide? paymentGuide;
@override@JsonKey(name: 'published_at')@DateSerializer() final  DateTime? publishedAt;

/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RambleCopyWith<_Ramble> get copyWith => __$RambleCopyWithImpl<_Ramble>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RambleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ramble&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.isCancelled, isCancelled) || other.isCancelled == isCancelled)&&(identical(other.cancellationDate, cancellationDate) || other.cancellationDate == cancellationDate)&&(identical(other.cancellationReason, cancellationReason) || other.cancellationReason == cancellationReason)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.date, date) || other.date == date)&&(identical(other.location, location) || other.location == location)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.meetingPoint, meetingPoint) || other.meetingPoint == meetingPoint)&&(identical(other.meetingLatitude, meetingLatitude) || other.meetingLatitude == meetingLatitude)&&(identical(other.meetingLongitude, meetingLongitude) || other.meetingLongitude == meetingLongitude)&&(identical(other.maxParticipants, maxParticipants) || other.maxParticipants == maxParticipants)&&const DeepCollectionEquality().equals(other._prices, _prices)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.estimatedDuration, estimatedDuration) || other.estimatedDuration == estimatedDuration)&&(identical(other.equipmentNeeded, equipmentNeeded) || other.equipmentNeeded == equipmentNeeded)&&(identical(other.prerequisites, prerequisites) || other.prerequisites == prerequisites)&&(identical(other.coverImage, coverImage) || other.coverImage == coverImage)&&(identical(other.additionalDocumentsUrl, additionalDocumentsUrl) || other.additionalDocumentsUrl == additionalDocumentsUrl)&&const DeepCollectionEquality().equals(other._guides, _guides)&&(identical(other.placesLeft, placesLeft) || other.placesLeft == placesLeft)&&(identical(other.maxParticipantsPerReservation, maxParticipantsPerReservation) || other.maxParticipantsPerReservation == maxParticipantsPerReservation)&&(identical(other.paymentGuideId, paymentGuideId) || other.paymentGuideId == paymentGuideId)&&(identical(other.paymentEnabled, paymentEnabled) || other.paymentEnabled == paymentEnabled)&&(identical(other.paymentRequired, paymentRequired) || other.paymentRequired == paymentRequired)&&(identical(other.paymentGuide, paymentGuide) || other.paymentGuide == paymentGuide)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,isCancelled,cancellationDate,cancellationReason,description,type,date,location,zone,meetingPoint,meetingLatitude,meetingLongitude,maxParticipants,const DeepCollectionEquality().hash(_prices),difficulty,estimatedDuration,equipmentNeeded,prerequisites,coverImage,additionalDocumentsUrl,const DeepCollectionEquality().hash(_guides),placesLeft,maxParticipantsPerReservation,paymentGuideId,paymentEnabled,paymentRequired,paymentGuide,publishedAt]);

@override
String toString() {
  return 'Ramble(id: $id, title: $title, isCancelled: $isCancelled, cancellationDate: $cancellationDate, cancellationReason: $cancellationReason, description: $description, type: $type, date: $date, location: $location, zone: $zone, meetingPoint: $meetingPoint, meetingLatitude: $meetingLatitude, meetingLongitude: $meetingLongitude, maxParticipants: $maxParticipants, prices: $prices, difficulty: $difficulty, estimatedDuration: $estimatedDuration, equipmentNeeded: $equipmentNeeded, prerequisites: $prerequisites, coverImage: $coverImage, additionalDocumentsUrl: $additionalDocumentsUrl, guides: $guides, placesLeft: $placesLeft, maxParticipantsPerReservation: $maxParticipantsPerReservation, paymentGuideId: $paymentGuideId, paymentEnabled: $paymentEnabled, paymentRequired: $paymentRequired, paymentGuide: $paymentGuide, publishedAt: $publishedAt)';
}


}

/// @nodoc
abstract mixin class _$RambleCopyWith<$Res> implements $RambleCopyWith<$Res> {
  factory _$RambleCopyWith(_Ramble value, $Res Function(_Ramble) _then) = __$RambleCopyWithImpl;
@override @useResult
$Res call({
 int id, String title,@JsonKey(name: 'is_cancelled') bool isCancelled,@JsonKey(name: 'cancellation_date')@DateSerializer() DateTime? cancellationDate,@JsonKey(name: 'cancellation_reason') String? cancellationReason, String? description, String type,@DateSerializer() DateTime? date, String? location, String? zone,@JsonKey(name: 'meeting_point') String? meetingPoint,@JsonKey(name: 'meeting_latitude') double? meetingLatitude,@JsonKey(name: 'meeting_longitude') double? meetingLongitude,@JsonKey(name: 'max_participants') int? maxParticipants, List<RamblePrice> prices, String difficulty,@DurationSerializer()@JsonKey(name: 'estimated_duration') Duration? estimatedDuration,@JsonKey(name: 'equipment_needed') String? equipmentNeeded, String? prerequisites,@JsonKey(name: 'cover_image') String? coverImage,@JsonKey(name: 'additional_documents_url') String? additionalDocumentsUrl, List<Guide> guides,@JsonKey(name: 'places_left') int? placesLeft,@JsonKey(name: 'max_participants_per_reservation') int maxParticipantsPerReservation,@JsonKey(name: 'payment_guide_id') int? paymentGuideId,@JsonKey(name: 'payment_enabled') bool paymentEnabled,@JsonKey(name: 'payment_required') bool paymentRequired,@JsonKey(name: 'payment_guide') Guide? paymentGuide,@JsonKey(name: 'published_at')@DateSerializer() DateTime? publishedAt
});


@override $GuideCopyWith<$Res>? get paymentGuide;

}
/// @nodoc
class __$RambleCopyWithImpl<$Res>
    implements _$RambleCopyWith<$Res> {
  __$RambleCopyWithImpl(this._self, this._then);

  final _Ramble _self;
  final $Res Function(_Ramble) _then;

/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? isCancelled = null,Object? cancellationDate = freezed,Object? cancellationReason = freezed,Object? description = freezed,Object? type = null,Object? date = freezed,Object? location = freezed,Object? zone = freezed,Object? meetingPoint = freezed,Object? meetingLatitude = freezed,Object? meetingLongitude = freezed,Object? maxParticipants = freezed,Object? prices = null,Object? difficulty = null,Object? estimatedDuration = freezed,Object? equipmentNeeded = freezed,Object? prerequisites = freezed,Object? coverImage = freezed,Object? additionalDocumentsUrl = freezed,Object? guides = null,Object? placesLeft = freezed,Object? maxParticipantsPerReservation = null,Object? paymentGuideId = freezed,Object? paymentEnabled = null,Object? paymentRequired = null,Object? paymentGuide = freezed,Object? publishedAt = freezed,}) {
  return _then(_Ramble(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isCancelled: null == isCancelled ? _self.isCancelled : isCancelled // ignore: cast_nullable_to_non_nullable
as bool,cancellationDate: freezed == cancellationDate ? _self.cancellationDate : cancellationDate // ignore: cast_nullable_to_non_nullable
as DateTime?,cancellationReason: freezed == cancellationReason ? _self.cancellationReason : cancellationReason // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as String?,meetingPoint: freezed == meetingPoint ? _self.meetingPoint : meetingPoint // ignore: cast_nullable_to_non_nullable
as String?,meetingLatitude: freezed == meetingLatitude ? _self.meetingLatitude : meetingLatitude // ignore: cast_nullable_to_non_nullable
as double?,meetingLongitude: freezed == meetingLongitude ? _self.meetingLongitude : meetingLongitude // ignore: cast_nullable_to_non_nullable
as double?,maxParticipants: freezed == maxParticipants ? _self.maxParticipants : maxParticipants // ignore: cast_nullable_to_non_nullable
as int?,prices: null == prices ? _self._prices : prices // ignore: cast_nullable_to_non_nullable
as List<RamblePrice>,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as String,estimatedDuration: freezed == estimatedDuration ? _self.estimatedDuration : estimatedDuration // ignore: cast_nullable_to_non_nullable
as Duration?,equipmentNeeded: freezed == equipmentNeeded ? _self.equipmentNeeded : equipmentNeeded // ignore: cast_nullable_to_non_nullable
as String?,prerequisites: freezed == prerequisites ? _self.prerequisites : prerequisites // ignore: cast_nullable_to_non_nullable
as String?,coverImage: freezed == coverImage ? _self.coverImage : coverImage // ignore: cast_nullable_to_non_nullable
as String?,additionalDocumentsUrl: freezed == additionalDocumentsUrl ? _self.additionalDocumentsUrl : additionalDocumentsUrl // ignore: cast_nullable_to_non_nullable
as String?,guides: null == guides ? _self._guides : guides // ignore: cast_nullable_to_non_nullable
as List<Guide>,placesLeft: freezed == placesLeft ? _self.placesLeft : placesLeft // ignore: cast_nullable_to_non_nullable
as int?,maxParticipantsPerReservation: null == maxParticipantsPerReservation ? _self.maxParticipantsPerReservation : maxParticipantsPerReservation // ignore: cast_nullable_to_non_nullable
as int,paymentGuideId: freezed == paymentGuideId ? _self.paymentGuideId : paymentGuideId // ignore: cast_nullable_to_non_nullable
as int?,paymentEnabled: null == paymentEnabled ? _self.paymentEnabled : paymentEnabled // ignore: cast_nullable_to_non_nullable
as bool,paymentRequired: null == paymentRequired ? _self.paymentRequired : paymentRequired // ignore: cast_nullable_to_non_nullable
as bool,paymentGuide: freezed == paymentGuide ? _self.paymentGuide : paymentGuide // ignore: cast_nullable_to_non_nullable
as Guide?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Ramble
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GuideCopyWith<$Res>? get paymentGuide {
    if (_self.paymentGuide == null) {
    return null;
  }

  return $GuideCopyWith<$Res>(_self.paymentGuide!, (value) {
    return _then(_self.copyWith(paymentGuide: value));
  });
}
}


/// @nodoc
mixin _$RamblePrice {

 String get label; double get amount;
/// Create a copy of RamblePrice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RamblePriceCopyWith<RamblePrice> get copyWith => _$RamblePriceCopyWithImpl<RamblePrice>(this as RamblePrice, _$identity);

  /// Serializes this RamblePrice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RamblePrice&&(identical(other.label, label) || other.label == label)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,amount);

@override
String toString() {
  return 'RamblePrice(label: $label, amount: $amount)';
}


}

/// @nodoc
abstract mixin class $RamblePriceCopyWith<$Res>  {
  factory $RamblePriceCopyWith(RamblePrice value, $Res Function(RamblePrice) _then) = _$RamblePriceCopyWithImpl;
@useResult
$Res call({
 String label, double amount
});




}
/// @nodoc
class _$RamblePriceCopyWithImpl<$Res>
    implements $RamblePriceCopyWith<$Res> {
  _$RamblePriceCopyWithImpl(this._self, this._then);

  final RamblePrice _self;
  final $Res Function(RamblePrice) _then;

/// Create a copy of RamblePrice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? amount = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RamblePrice].
extension RamblePricePatterns on RamblePrice {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RamblePrice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RamblePrice() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RamblePrice value)  $default,){
final _that = this;
switch (_that) {
case _RamblePrice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RamblePrice value)?  $default,){
final _that = this;
switch (_that) {
case _RamblePrice() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  double amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RamblePrice() when $default != null:
return $default(_that.label,_that.amount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  double amount)  $default,) {final _that = this;
switch (_that) {
case _RamblePrice():
return $default(_that.label,_that.amount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  double amount)?  $default,) {final _that = this;
switch (_that) {
case _RamblePrice() when $default != null:
return $default(_that.label,_that.amount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RamblePrice implements RamblePrice {
  const _RamblePrice({required this.label, required this.amount});
  factory _RamblePrice.fromJson(Map<String, dynamic> json) => _$RamblePriceFromJson(json);

@override final  String label;
@override final  double amount;

/// Create a copy of RamblePrice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RamblePriceCopyWith<_RamblePrice> get copyWith => __$RamblePriceCopyWithImpl<_RamblePrice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RamblePriceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RamblePrice&&(identical(other.label, label) || other.label == label)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,amount);

@override
String toString() {
  return 'RamblePrice(label: $label, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$RamblePriceCopyWith<$Res> implements $RamblePriceCopyWith<$Res> {
  factory _$RamblePriceCopyWith(_RamblePrice value, $Res Function(_RamblePrice) _then) = __$RamblePriceCopyWithImpl;
@override @useResult
$Res call({
 String label, double amount
});




}
/// @nodoc
class __$RamblePriceCopyWithImpl<$Res>
    implements _$RamblePriceCopyWith<$Res> {
  __$RamblePriceCopyWithImpl(this._self, this._then);

  final _RamblePrice _self;
  final $Res Function(_RamblePrice) _then;

/// Create a copy of RamblePrice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? amount = null,}) {
  return _then(_RamblePrice(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
