import 'package:balade/themes/lucide_icons.dart';
import 'dart:convert';

import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/widget/ramble_form/widgets/zone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'management_app.dart';
import '../support/fields.dart';
import '../support/fonts.dart';

const _mapsLabel = 'Coller un lien Google Maps ou des coordonnées';

Finder _field(String label) => managementField(label, type: TextFormField);

Future<void> _fill(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pump();
}

String _valueOf(WidgetTester tester, String label) => tester.widget<TextFormField>(_field(label)).controller!.text;

Future<void> _openCreationForm(WidgetTester tester, FakeApi api, Size size) =>
    pumpManagementApp(tester, api: api, location: '/admin/nouvelle-balade', user: admin, size: size);

/// [ramble] with every field the form requires, so that only the zone may stop its saving.
Ramble _complete(Ramble ramble) => ramble.copyWith(
  description: 'Une matinée en forêt.',
  meetingPoint: 'Parking de l\'étang',
  prices: const [RamblePrice(label: 'Adulte', amount: 12)],
);

Future<void> _chooseZone(WidgetTester tester, String zone) async {
  await tester.ensureVisible(find.text(zone));
  await tester.pumpAndSettle();
  await tester.tap(find.text(zone));
  await tester.pumpAndSettle();
}

/// Fills every required field of the creation form, but the zone.
Future<void> _fillAllButZone(WidgetTester tester) async {
  await _fill(tester, 'Titre de la balade', 'Sortie brame');
  await _fill(tester, 'Description', 'Écouter les cerfs');
  await _fill(tester, 'Lieu général', 'Paimpont');
  await _fill(tester, 'Point de rendez-vous', 'Parking de l\'étang');
  await _fill(tester, 'Nombre maximum de participants', '12');
  await _fill(tester, 'Prix (€)', '10');
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('on a phone, the creation form fits 390 px with its title, cards and fixed action bar', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      expect(tester.takeException(), isNull);
      expect(find.byType(AppBar), findsNothing);
      expect(find.descendant(of: find.byType(ManagementPageHeader), matching: find.text('Nouvelle balade')), findsOneWidget);
      expect(find.text('Informations générales'), findsOneWidget);

      // The action bar is at the bottom of the screen, before and after scrolling the form
      final create = find.widgetWithText(FilledButton, 'Créer la balade');
      expect(create, findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Annuler'), findsOneWidget);
      expect(tester.getBottomLeft(create).dy, greaterThan(700));
      expect(tester.getBottomLeft(create).dy, lessThanOrEqualTo(844));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(create).dy, greaterThan(700));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the labels of the form are readable on one line, and the duration fields do not overlap', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      final publish = find.text('Publier maintenant');
      await tester.ensureVisible(publish);
      await tester.pumpAndSettle();
      expect(tester.getSize(publish).height, lessThan(24), reason: 'a single line of text');

      final hours = managementField('Durée estimée', type: DropdownButtonFormField<int>);
      final minutes = managementField('Minutes', type: DropdownButtonFormField<int>);
      await tester.ensureVisible(hours);
      await tester.pumpAndSettle();
      expect(tester.getRect(hours).overlaps(tester.getRect(minutes)), isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('on desktop, the form is limited to about 800 px wide', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, desktop);

      expect(tester.takeException(), isNull);
      final card = find.ancestor(of: find.text('Informations générales'), matching: find.byType(Card)).first;
      expect(tester.getSize(card).width, lessThanOrEqualTo(800));
      expect(tester.getSize(card).width, greaterThan(600));
    });
  });

  testWidgets('pasting a Google Maps link fills the latitude and the longitude', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      await _fill(tester, _mapsLabel, 'https://www.google.com/maps/place/Paimpont/@48.1,-2.2,15z/data=!3d48.0123!4d-2.1456');

      expect(_valueOf(tester, 'Latitude'), '48.0123');
      expect(_valueOf(tester, 'Longitude'), '-2.1456');
    });
  });

  testWidgets('pasting plain coordinates fills the latitude and the longitude', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      await _fill(tester, _mapsLabel, '48.8566, 2.3522');

      expect(_valueOf(tester, 'Latitude'), '48.8566');
      expect(_valueOf(tester, 'Longitude'), '2.3522');
    });
  });

  testWidgets('an input that is neither a link nor coordinates is reported, and leaves the coordinates alone', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      await _fill(tester, 'Latitude', '10');
      await _fill(tester, 'Longitude', '20');
      await _fill(tester, _mapsLabel, 'devant la boulangerie');

      expect(find.text('Lien ou coordonnées non reconnus'), findsOneWidget);
      expect(_valueOf(tester, 'Latitude'), '10');
      expect(_valueOf(tester, 'Longitude'), '20');
    });
  });

  testWidgets('coordinates out of range are reported', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      await _fill(tester, _mapsLabel, '148.8566, 2.3522');

      expect(find.text('Lien ou coordonnées non reconnus'), findsOneWidget);
    });
  });

  testWidgets('creating a balade sends the coordinates taken from the pasted link', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);

      await _fill(tester, 'Titre de la balade', 'Sortie brame');
      await _fill(tester, 'Description', 'Écouter les cerfs');
      await _chooseZone(tester, 'Brocéliande');
      await _fill(tester, 'Lieu général', 'Paimpont');
      await _fill(tester, 'Point de rendez-vous', 'Parking de l\'étang');
      await _fill(tester, _mapsLabel, '48.0123, -2.1456');
      await _fill(tester, 'Nombre maximum de participants', '12');
      await _fill(tester, 'Prix (€)', '10');

      await tester.tap(find.widgetWithText(FilledButton, 'Créer la balade'));
      await tester.pumpAndSettle();

      final post = api.requests.where((r) => r.method == 'POST' && r.url.path.endsWith('/rambles'));
      expect(post, hasLength(1));
      final body = jsonDecode(post.single.body) as Map<String, dynamic>;
      expect(body['title'], 'Sortie brame');
      expect(body['meeting_latitude'], 48.0123);
      expect(body['meeting_longitude'], -2.1456);
      expect(body['zone'], 'broceliande');
    });
  });

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('$name, the zone comes first in « Lieu et logistique », as two buttons with none chosen', (tester) async {
      final api = FakeApi();
      await withFakeApi(api, () async {
        await _openCreationForm(tester, api, size);

        final rennes = find.text('Rennes');
        await tester.ensureVisible(rennes);
        await tester.pumpAndSettle();
        expect(find.text('Zone'), findsOneWidget);
        expect(find.text('Brocéliande'), findsOneWidget);
        expect(tester.getTopLeft(find.text('Lieu et logistique')).dy, lessThan(tester.getTopLeft(rennes).dy));
        expect(tester.getTopLeft(rennes).dy, lessThan(tester.getTopLeft(_field('Lieu général')).dy));
        expect(
          find.descendant(of: find.byType(ZoneField), matching: find.byIcon(LucideIcons.check)),
          findsNothing,
          reason: 'no zone chosen beforehand',
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a balade cannot be created without a zone', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await _openCreationForm(tester, api, phone);
      await _fillAllButZone(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Créer la balade'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'POST'), isEmpty);
      expect(find.text('Choisissez la zone de la balade'), findsOneWidget);
    });
  });

  testWidgets('editing a balade sends its zone, or the one chosen instead', (tester) async {
    final api = FakeApi(rambles: [_complete(balade(5, inDays: 4, zone: 'rennes'))]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/modifier-balade/5', user: admin, size: phone);

      await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
      await tester.pumpAndSettle();
      expect(jsonDecode(api.requests.lastWhere((r) => r.method == 'PUT').body)['zone'], 'rennes');

      await pumpManagementApp(tester, api: api, location: '/admin/modifier-balade/5', user: admin, size: phone);
      await _chooseZone(tester, 'Brocéliande');
      await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
      await tester.pumpAndSettle();
      expect(jsonDecode(api.requests.lastWhere((r) => r.method == 'PUT').body)['zone'], 'broceliande');
    });
  });

  testWidgets('a balade saved before zones existed cannot be saved again without one', (tester) async {
    final api = FakeApi(rambles: [_complete(balade(5, inDays: 4, zone: null))]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/modifier-balade/5', user: admin, size: phone);

      await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
      await tester.pumpAndSettle();

      expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
      expect(find.text('Choisissez la zone de la balade'), findsOneWidget);
    });
  });

  testWidgets('the edition form fits 390 px, shows the balade and has an Enregistrer action', (tester) async {
    final api = FakeApi(rambles: [balade(5, inDays: 4, title: 'Sortie champignons')]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/modifier-balade/5', user: admin, size: phone);

      expect(tester.takeException(), isNull);
      expect(find.byType(AppBar), findsNothing);
      expect(find.descendant(of: find.byType(ManagementPageHeader), matching: find.text('Modifier la balade')), findsOneWidget);
      expect(_valueOf(tester, 'Titre de la balade'), 'Sortie champignons');
      expect(find.widgetWithText(FilledButton, 'Enregistrer'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Annuler'), findsOneWidget);
    });
  });

  testWidgets('Annuler leaves the form for the balades list', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 2)]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/nouvelle-balade', user: admin, size: phone);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Annuler'));
      await tester.pumpAndSettle();

      expect(currentLocation(tester), '/admin');
    });
  });

  testWidgets('a tariff reads whole in its field, its bin on the line of the field', (tester) async {
    await loadAppFonts();
    final api = FakeApi(
      guides: const [vera],
      rambles: [
        balade(1, inDays: 3).copyWith(
          prices: const [
            RamblePrice(label: 'Adulte', amount: 20),
            RamblePrice(label: 'Enfant (moins de 12 ans)', amount: 10),
          ],
        ),
      ],
    );
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/modifier-balade/1', user: admin, size: desktop);
      final field = find.widgetWithText(TextFormField, 'Enfant (moins de 12 ans)');
      final editable = tester.renderObject<RenderBox>(find.descendant(of: field, matching: find.byType(EditableText)));
      final words = TextPainter(
        text: TextSpan(
          text: 'Enfant (moins de 12 ans)',
          style: tester.widget<EditableText>(find.descendant(of: field, matching: find.byType(EditableText))).style,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(editable.size.width, greaterThanOrEqualTo(words.width));
      expect(tester.getCenter(find.byTooltip('Supprimer').at(1)).dy, closeTo(tester.getCenter(field).dy, 2));
    });
  });
}
