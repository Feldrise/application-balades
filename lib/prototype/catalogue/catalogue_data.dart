// PROTOTYPE — throwaway (branche proto/catalogue-fiche). Données du catalogue et de la fiche balade.
// Les vraies balades de l'API. En décembre il n'y en a que deux à venir : le mode « démo » (par défaut) reprend les
// balades passées depuis août et les décale de 16 semaines (même jour de la semaine), pour juger un programme rempli
// avec de vraies photos, de vrais textes et de vrais tarifs. `?donnees=reelles` montre l'API telle quelle.
import 'package:balade/core/constants.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

final demoData = ValueNotifier<bool>(true);

const _shift = Duration(days: 112);


Future<List<Ramble>>? _loading;

/// Toutes les balades de l'API, chargées une fois.
Future<List<Ramble>> _fetchAll() => _loading ??= RamblesService.instance.fetchRambles(isCancelled: false);

final _cache = <bool, Future<List<Ramble>>>{};

/// Les balades à venir, triées par date, dans le mode de données courant (calculées une fois par mode).
Future<List<Ramble>> upcomingRambles() => _cache[demoData.value] ??= _upcoming();

Future<List<Ramble>> _upcoming() async {
  final all = await _fetchAll();
  final now = DateTime.now();
  final list = <Ramble>[];
  for (final r in all) {
    if (r.date == null || !r.isPublished) continue;
    if (r.date!.isAfter(now)) {
      list.add(r);
    } else if (demoData.value && r.date!.isAfter(now.subtract(_shift))) {
      list.add(r.copyWith(date: r.date!.add(_shift)));
    }
  }
  list.sort((a, b) => a.date!.compareTo(b.date!));
  return list;
}

Future<Ramble?> rambleById(int id) async => (await upcomingRambles()).where((r) => r.id == id).firstOrNull;

/// Les autres dates de la même balade (même titre), pour le regroupement.
Future<List<Ramble>> sessionsOf(Ramble r) async => (await upcomingRambles()).where((o) => o.title == r.title).toList();

// --- Formats

final _day = DateFormat('EEE d MMM', 'fr');
final _dayLong = DateFormat('EEEE d MMMM', 'fr');
final _month = DateFormat('MMMM yyyy', 'fr');
final _hour = DateFormat("H'h'mm", 'fr');

String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
DateTime local(Ramble r) => r.date!.toLocal();
String dayShort(Ramble r) => cap(_day.format(local(r)));
String dayLong(Ramble r) => cap(_dayLong.format(local(r)));
String monthOf(Ramble r) => cap(_month.format(local(r)));
String hourOf(Ramble r) => _hour.format(local(r)).replaceAll('h00', 'h');
String weekdayAbbr(Ramble r) => DateFormat('EEE', 'fr').format(local(r)).replaceAll('.', '');
String dayNumber(Ramble r) => '${local(r).day}';
String monthAbbr(Ramble r) => DateFormat('MMM', 'fr').format(local(r)).replaceAll('.', '');

String duration(Ramble r) {
  final d = r.estimatedDuration;
  if (d == null) return '';
  final h = d.inHours, m = d.inMinutes.remainder(60);
  return m == 0 ? '${h}h' : '${h}h${m.toString().padLeft(2, '0')}';
}

String euros(double v) => v == v.roundToDouble() ? '${v.toStringAsFixed(0)} €' : '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

double fromPrice(Ramble r) => r.prices.isEmpty ? 0 : r.prices.map((p) => p.amount).reduce((a, b) => a < b ? a : b);

String coverUrl(Ramble r) => '$kBaseUrl/uploads/ramble/${r.id}/${r.coverImage}';

/// Rennes ou Brocéliande, déduit du lieu (heuristique du prototype : l'API n'a pas ce champ).
String areaOf(Ramble r) {
  final l = '${r.location} ${r.meetingPoint}'.toLowerCase();
  return ['paimpont', 'concoret', 'brocéliande', 'broceliande', 'tréhorenteuc', 'néant'].any(l.contains) ? 'Brocéliande' : 'Rennes';
}

bool isFull(Ramble r) => r.placesLeft != null && r.placesLeft! <= 0;

/// Seuil « plus que N places » : 3 places ou moins.
bool isFew(Ramble r) => r.placesLeft != null && r.placesLeft! > 0 && r.placesLeft! <= 3;

String placesText(Ramble r) {
  if (r.placesLeft == null) return 'Places illimitées';
  if (isFull(r)) return 'Complet · liste d\'attente';
  if (isFew(r)) return r.placesLeft == 1 ? 'Plus qu\'1 place' : 'Plus que ${r.placesLeft} places';
  return '${r.placesLeft} places restantes';
}

// --- Guides : présentation et portrait en dur (décision de la page d'accueil), l'avatar de l'API sinon.

ProtoGuide? protoGuideOf(Guide g) => protoGuides.where((p) => p.firstName == g.firstName).firstOrNull;

String guideName(Guide g) => '${g.firstName} ${g.lastName}';
String? guideAvatarUrl(Guide g) => g.avatar == null || g.avatar!.isEmpty ? null : '$kBaseUrl/uploads/guide/${g.id}/${g.avatar}';
String guidePitch(Guide g) => protoGuideOf(g)?.pitch ?? (g.bio?.isNotEmpty == true ? g.bio! : (g.specialties ?? ''));
String guideTopics(Guide g) => protoGuideOf(g)?.topics.join(' · ') ?? (g.specialties ?? '');
