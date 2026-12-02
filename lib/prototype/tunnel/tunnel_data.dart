// PROTOTYPE — throwaway (branche proto/tunnel-reservation).
// Données factices du tunnel de réservation : rien n'est envoyé à l'API. Les balades sont les vraies (photo, titre,
// guides, tarifs), les réservations sont inventées et vivent en mémoire.
import 'dart:math' as math;

import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/prototype/catalogue/catalogue_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

const tunnelKeys = ['A', 'B', 'C'];
final tunnelVariant = ValueNotifier<int>(1);

void syncTunnel(GoRouterState state) {
  final v = tunnelKeys.indexOf(state.uri.queryParameters['tunnel'] ?? '');
  if (v >= 0 && v != tunnelVariant.value) WidgetsBinding.instance.addPostFrameCallback((_) => tunnelVariant.value = v);
}

/// Ajoute la variante courante à un chemin, pour qu'elle survive à la navigation.
String t(String path) => '$path${path.contains('?') ? '&' : '?'}tunnel=${tunnelKeys[tunnelVariant.value]}';

void go(BuildContext context, String path) => context.go(t(path));

enum ResaStatus { pending, confirmed, waitingList, cancelled }

class MockParticipant {
  MockParticipant(this.first, this.last, this.tariff, this.amount, {this.booker = false});
  String first, last, tariff;
  double amount;
  bool booker;
  String get name => '$first $last';
}

class VoucherUse {
  const VoucherUse(this.code, this.cents);
  final String code;
  final int cents;
}

class MockResa {
  MockResa({required this.id, required this.ramble, required this.date, required this.status, required this.participants, this.paidCents = 0, this.email = 'claire.martin@exemple.fr'});
  final int id;
  Ramble ramble;
  DateTime date;
  ResaStatus status;
  List<MockParticipant> participants;
  int paidCents;
  final List<VoucherUse> vouchers = [];
  String email;

  int get totalCents => participants.fold(0, (s, p) => s + (p.amount * 100).round());
  int get voucherCents => vouchers.fold(0, (s, v) => s + v.cents);
  int get dueCents => math.max(0, totalCents - paidCents - voucherCents);
  bool get pays => ramble.paymentEnabled && totalCents > 0;
  bool get paid => pays && dueCents == 0 && (paidCents > 0 || voucherCents > 0);
  DateTime get opening => date.subtract(const Duration(days: 3));
  DateTime get deadline => date.subtract(const Duration(hours: 12));
  bool get isPast => date.isBefore(DateTime.now());
  bool get canConfirm {
    final now = DateTime.now();
    return status == ResaStatus.pending && !now.isBefore(opening) && now.isBefore(deadline);
  }

  bool get toPay => status == ResaStatus.confirmed && pays && dueCents > 0;
  bool get actionNeeded => canConfirm || toPay;
  String get title => ramble.title;
  String get place => ramble.location ?? '';
  String get meetingPoint => (ramble.meetingPoint?.isNotEmpty ?? false) ? ramble.meetingPoint! : place;
}

/// La réservation en cours de saisie, partagée par les variantes.
class FormDraft extends ChangeNotifier {
  FormDraft(this.ramble) : lines = [MockParticipant('', '', ramble.prices.isEmpty ? '' : ramble.prices.first.label, ramble.prices.isEmpty ? 0 : ramble.prices.first.amount)];
  final Ramble ramble;
  List<MockParticipant> lines;
  String email = '', phone = '';
  bool showErrors = false;
  int step = 0;

  void update(VoidCallback f) {
    f();
    notifyListeners();
  }

  int get total => lines.length;
  int get max => math.max(ramble.maxParticipantsPerReservation, 1);
  int countFor(String label) => lines.where((l) => l.tariff == label).length;
  int get estimatedCents => lines.fold(0, (s, l) => s + (l.amount * 100).round());
  bool get waitingList => ramble.placesLeft != null && total > ramble.placesLeft!;
  bool get hasTariffChoice => ramble.prices.length > 1;

  void inc(RamblePrice p) => update(() {
    if (total < max) lines.add(MockParticipant('', '', p.label, p.amount));
  });

  void dec(RamblePrice p) => update(() {
    if (total <= 1) return;
    final i = lines.lastIndexWhere((l) => l.tariff == p.label && l.first.isEmpty && l.last.isEmpty);
    final j = i >= 0 ? i : lines.lastIndexWhere((l) => l.tariff == p.label);
    if (j >= 0) lines.removeAt(j);
  });

  void setBooker(int i, bool v) => update(() {
    for (var k = 0; k < lines.length; k++) {
      lines[k].booker = k == i ? v : false;
    }
  });

  void setTariff(int i, RamblePrice p) => update(() {
    lines[i].tariff = p.label;
    lines[i].amount = p.amount;
  });

  String? lineError(MockParticipant l, String which) {
    if (!showErrors) return null;
    return (which == 'first' ? l.first : l.last).trim().isEmpty ? 'Requis' : null;
  }

  String? get emailError {
    if (!showErrors) return null;
    final e = email.trim();
    if (e.isEmpty) return 'Email requis';
    if (!RegExp(r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$').hasMatch(e)) return 'Adresse email invalide';
    return null;
  }

  bool get namesValid => lines.every((l) => l.first.trim().isNotEmpty && l.last.trim().isNotEmpty);
  bool get valid => namesValid && RegExp(r'^[\w.+-]+@([\w-]+\.)+[a-zA-Z]{2,}$').hasMatch(email.trim());
}

class Tunnel extends ChangeNotifier {
  List<MockResa>? resas;
  List<Ramble> all = [];
  Ramble? main;

  Ramble? rambleById(int id) => all.where((r) => r.id == id).firstOrNull;
  final Map<int, FormDraft> _forms = {};
  Future<void>? _loading;

  Future<void> ensure() => _loading ??= _build();

  void update(VoidCallback f) {
    f();
    notifyListeners();
  }

  FormDraft formFor(Ramble r) => _forms[r.id] ??= FormDraft(r);

  void reset() {
    _forms.clear();
    _loading = null;
    resas = null;
    notifyListeners();
  }

  MockResa? byId(int id) => resas?.where((r) => r.id == id).firstOrNull;

  Future<void> _build() async {
    all = await upcomingRambles();
    final seen = <String>{};
    final distinct = [
      for (final r in all)
        if (seen.add(r.title)) r,
    ];
    final payable = distinct.where((r) => r.paymentEnabled && r.prices.isNotEmpty).toList()..sort((a, b) => b.prices.length.compareTo(a.prices.length));
    final pool = payable.isEmpty ? distinct : payable;
    final pick = [for (var i = 0; i < 6; i++) pool[i % pool.length]];
    main = pick.first;

    final now = DateTime.now();
    DateTime day(int d, [int h = 10]) => DateTime(now.year, now.month, now.day + d, h);
    RamblePrice adult(Ramble r) => r.prices.isEmpty ? const RamblePrice(label: 'Tarif unique', amount: 0) : r.prices.first;
    RamblePrice child(Ramble r) => r.prices.isEmpty ? const RamblePrice(label: 'Tarif unique', amount: 0) : r.prices.last;
    MockParticipant p(Ramble r, String f, String l, {bool kid = false, bool booker = false}) {
      final price = kid ? child(r) : adult(r);
      return MockParticipant(f, l, price.label, price.amount, booker: booker);
    }

    final r0 = pick[0], r1 = pick[1], r2 = pick[2], r3 = pick[3], r4 = pick[4];
    resas = [
      // La réservation « qu'on vient de faire » : sur la balade de la fiche, à sa vraie date.
      MockResa(id: 100, ramble: r0, date: r0.date!.toLocal(), status: ResaStatus.pending, participants: [p(r0, 'Claire', 'Martin', booker: true), p(r0, 'Hugo', 'Martin', kid: true)]),
      MockResa(id: 101, ramble: r1, date: day(2), status: ResaStatus.pending, participants: [p(r1, 'Claire', 'Martin', booker: true), p(r1, 'Paul', 'Martin'), p(r1, 'Hugo', 'Martin', kid: true)]),
      MockResa(id: 103, ramble: r2, date: day(1, 14), status: ResaStatus.confirmed, participants: [p(r2, 'Claire', 'Martin', booker: true), p(r2, 'Inès', 'Durand')]),
      MockResa(
        id: 104,
        ramble: r3,
        date: day(12, 9),
        status: ResaStatus.waitingList,
        participants: [p(r3, 'Claire', 'Martin', booker: true), p(r3, 'Paul', 'Martin'), p(r3, 'Hugo', 'Martin', kid: true), p(r3, 'Léa', 'Martin', kid: true)],
      ),
      MockResa(id: 105, ramble: r4, date: day(-12, 10), status: ResaStatus.confirmed, participants: [p(r4, 'Claire', 'Martin', booker: true)])..paidCents = (adult(r4).amount * 100).round(),
      MockResa(id: 106, ramble: r1, date: day(-30, 10), status: ResaStatus.cancelled, participants: [p(r1, 'Claire', 'Martin', booker: true), p(r1, 'Paul', 'Martin')]),
    ];
    notifyListeners();
  }

  /// « Réserver » : remplace la réservation 100 par celle saisie.
  MockResa submit(FormDraft f) {
    final r = f.ramble;
    final date = r.date!.toLocal();
    final soon = date.difference(DateTime.now()) < const Duration(days: 3);
    final created = MockResa(
      id: 100,
      ramble: r,
      date: date,
      status: f.waitingList ? ResaStatus.waitingList : (soon ? ResaStatus.confirmed : ResaStatus.pending),
      participants: [for (final l in f.lines) MockParticipant(l.first.trim(), l.last.trim(), l.tariff, l.amount, booker: l.booker)],
      email: f.email.trim(),
    );
    update(() {
      resas!.removeWhere((x) => x.id == 100);
      resas!.insert(0, created);
      _forms.remove(r.id);
    });
    return created;
  }

  /// Bon cadeau factice : « VIDE » épuisé, « EXPI » expiré, « GROS » 200 €, tout autre code 30 €.
  String? useVoucher(MockResa r, String raw) {
    final code = raw.trim().toUpperCase();
    if (code.length < 4) return 'Saisissez le code inscrit sur le bon (XXXX-XXXX-XXXX-XXXX).';
    if (code.contains('VIDE')) return 'Ce bon cadeau est épuisé : il ne lui reste rien.';
    if (code.contains('EXPI')) return 'Ce bon cadeau est expiré : il ne peut plus être utilisé.';
    if (r.vouchers.any((v) => v.code == code)) return 'Ce bon est déjà utilisé sur ce paiement.';
    final balance = code.contains('GROS') ? 20000 : 3000;
    final use = math.min(balance, r.dueCents);
    update(() => r.vouchers.add(VoucherUse(code, use)));
    return null;
  }

  int voucherBalanceLeft(String code) => (code.contains('GROS') ? 20000 : 3000);
}

final tunnel = Tunnel();

// --- Formats

final _dayLong = DateFormat('EEEE d MMMM', 'fr');
final _dayShort = DateFormat('EEE d MMM', 'fr');
final _hourF = DateFormat("H'h'mm", 'fr');

String hourText(DateTime d) => _hourF.format(d).replaceAll('h00', 'h');
String dayLongText(DateTime d) => cap(_dayLong.format(d));
String dayShortText(DateTime d) => cap(_dayShort.format(d)).replaceAll('.', '');
String dateTimeText(DateTime d) => '${dayLongText(d)} à ${hourText(d)}';
String dayMonth(DateTime d) => DateFormat('d MMMM', 'fr').format(d);
String cents(int c) {
  if (c == 0) return '0 €';
  final e = c ~/ 100, r = c % 100;
  return r == 0 ? '$e €' : '$e,${r.toString().padLeft(2, '0')} €';
}

String people(int n) => n > 1 ? '$n personnes' : '1 personne';
String participantsText(int n) => n > 1 ? '$n participants' : '1 participant';

String statusLabel(MockResa r) => switch (r.status) {
  ResaStatus.pending => r.canConfirm ? 'À confirmer maintenant' : 'Réservée · à confirmer',
  ResaStatus.confirmed => r.paid ? 'Confirmée · payée' : (r.toPay ? 'Confirmée · à payer' : 'Confirmée'),
  ResaStatus.waitingList => 'Liste d\'attente',
  ResaStatus.cancelled => 'Annulée',
};

/// Ce qui reste à faire, en clair.
String nextStepText(MockResa r) {
  final from = dayMonth(r.opening), to = '${dayMonth(r.deadline)} à ${hourText(r.deadline)}';
  return switch (r.status) {
    ResaStatus.pending when r.canConfirm => 'Confirmez qui vient${r.pays ? ' et payez' : ''} avant le $to, sinon la réservation est annulée.',
    ResaStatus.pending => 'Vous confirmerez qui vient${r.pays ? ' et paierez' : ''} entre le $from et le $to.',
    ResaStatus.confirmed when r.toPay => 'Il reste ${cents(r.dueCents)} à payer, même après la balade.',
    ResaStatus.confirmed when r.isPast => 'Merci d\'être venus !',
    ResaStatus.confirmed => 'Tout est en ordre. Rendez-vous le ${dayMonth(r.date)} à ${hourText(r.date)}.',
    ResaStatus.waitingList => 'Vous passerez en entier dès que la place le permettra. On vous écrit à ce moment-là.',
    ResaStatus.cancelled => 'Cette réservation est annulée.',
  };
}
