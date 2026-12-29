import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import '../support/fake_card_payments.dart';
import 'gift_voucher_api.dart';
import '../support/fields.dart';

/// Sunday 29 November 2026.
final _today = DateTime(2026, 11, 29, 8);

const _rule = 'si elle coûte plus, le reste se paie par carte ; si elle coûte moins, le solde reste sur le bon.';

Ramble _priced(int id, String title, {required int inDays, required List<double> prices, bool payment = true}) =>
    balade(id, inDays: inDays, title: title).copyWith(
      paymentEnabled: payment,
      prices: [for (final (i, amount) in prices.indexed) RamblePrice(label: i == 0 ? 'Adulte' : 'Enfant', amount: amount)],
    );

/// The programme: three titles with online payment (one on two dates), adults at 12, 15 and 25 €; and a cheaper one
/// without online payment, which the voucher does not pay.
List<Ramble> _programme() => [
  _priced(1, 'Sortie champignons', inDays: 3, prices: [12, 6]),
  _priced(2, 'Sortie champignons', inDays: 10, prices: [12, 6]),
  _priced(3, 'Oiseaux du canal', inDays: 5, prices: [15]),
  _priced(4, 'Nuit des chouettes', inDays: 8, prices: [25, 10]),
  _priced(5, 'Balade sans paiement', inDays: 4, prices: [5], payment: false),
];

/// Runs [body] on [location], on [today], with the gift voucher routes and [_programme] served by the API.
Future<void> _onPage(
  WidgetTester tester,
  Future<void> Function(GiftVoucherApi api) body, {
  String location = '/bon-cadeau',
  Size size = phone,
  GiftVoucherApi Function(List<Ramble> rambles)? makeApi,
  FakeCardPayments? cards,
}) => withClock(Clock.fixed(_today), () async {
  final api = (makeApi ?? (rambles) => GiftVoucherApi(rambles: rambles))(_programme());
  await withFakeApi(api, () async {
    await pumpPublicApp(tester, api: api, location: location, size: size, cardPayments: cards);
    await body(api);
    expectNoOverflow(tester);
  });
});

/// The suggested amount whose accessible label starts with [amount], e.g. « 40 € » or « Autre ».
Finder _amount(String amount) => find.bySemanticsLabel(RegExp('^${RegExp.escape(amount)}, '));

Finder _cta(String label) => find.widgetWithText(CallToActionButton, label);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String text) async {
  final field = fieldNamed(label);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _fillBuyer(WidgetTester tester) async {
  await _enter(tester, 'Votre nom', 'Alice Martin');
  await _enter(tester, 'Votre email', 'alice@example.com');
}

/// The back of the browser or of the phone.
Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _completeCard(WidgetTester tester) => _tap(tester, find.text('Carte de test complète'));

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('a catalogue with nothing to show leads to the gift vouchers $name', (tester) async {
      final api = GiftVoucherApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/balades', size: size);

        await _tap(tester, find.text('Offrir une balade en bon cadeau'));

        expect(currentLocation(tester), '/bon-cadeau');
        expect(find.text('Composez votre bon cadeau'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });

    group('the gift voucher page $name', () {
      testWidgets('sells the voucher, 40 € chosen beforehand, with what it offers on the programme', (tester) async {
        await _onPage(size: size, tester, (api) async {
          expect(find.text('Offrez une balade nature, ils choisiront la date'), findsOneWidget);
          for (final amount in ['20\u00a0€, une personne', '40\u00a0€, un duo', '70\u00a0€, une famille', 'Autre, de 10\u00a0€ à 300\u00a0€']) {
            expect(find.bySemanticsLabel(amount), findsOneWidget, reason: amount);
          }
          expect(tester.getSemantics(_amount('40\u00a0€')), isSemantics(label: '40\u00a0€, un duo', isSelected: true));
          expect(_cta('Payer 40\u00a0€'), findsOneWidget);
          expect(
            find.text(
              'Avec 40\u00a0€, de quoi offrir un duo (2 adultes) sur 2 des 3 balades au programme. Les tarifs vont de 12\u00a0€ à 25\u00a0€ par adulte selon la balade : $_rule',
            ),
            findsOneWidget,
          );
          for (final section in ['Comment ça marche ?', 'Quelques balades au programme', 'Questions fréquentes', 'Consultez son solde']) {
            expect(find.text(section), findsOneWidget, reason: section);
          }
        });
      });

      testWidgets('the form comes right after the perks, before the programme and how it works', (tester) async {
        await _onPage(size: size, tester, (api) async {
          double top(String text) => tester.getTopLeft(find.text(text)).dy;
          final order = ['Composez votre bon cadeau', 'Quelques balades au programme', 'Comment ça marche ?', 'Questions fréquentes'].map(top).toList();
          expect(order, orderedEquals([...order]..sort()));
        });
      });

      testWidgets('the help of each field of the form is read whole, never cut', (tester) async {
        await _onPage(size: size, tester, (api) async {
          for (final help in ['Écrit sur le bon : «\u00a0de la part de …\u00a0»', 'Le bon vous y est envoyé, à vous de le transmettre']) {
            final paragraph = tester.renderObject<RenderParagraph>(find.text(help));
            expect(paragraph.didExceedMaxLines, isFalse, reason: help);
          }
        });
      });

      testWidgets('the purchase of a voucher, its payment by card and the thanks', (tester) async {
        final cards = FakeCardPayments();
        await _onPage(size: size, cards: cards, tester, (api) async {
          await _tap(tester, _amount('70\u00a0€'));
          await _enter(tester, 'Pour qui ? (facultatif)', 'Léa');
          await _enter(tester, 'Votre message (facultatif)', 'Joyeux anniversaire !');
          await _fillBuyer(tester);
          await _tap(tester, _cta('Payer 70\u00a0€'));

          expect(api.purchases, [
            {
              'buyer_name': 'Alice Martin',
              'buyer_email': 'alice@example.com',
              'amount': 7000,
              'beneficiary_name': 'Léa',
              'message': 'Joyeux anniversaire !',
              'newsletter': false,
            },
          ]);
          expect(find.text('Plus qu\'à payer'), findsOneWidget);
          expect(find.text('Pour Léa, de la part de Alice Martin'), findsOneWidget);
          expect(find.textContaining('Envoyé à alice@example.com dès le paiement confirmé'), findsOneWidget);
          expect(tester.widget<CallToActionButton>(_cta('Payer 70\u00a0€')).onPressed, isNull, reason: 'the card is not entered yet');
          expectNoOverflow(tester);

          await _completeCard(tester);
          await _tap(tester, _cta('Payer 70\u00a0€'));

          expect(cards.paid, [('pk_test_vera', 'pi_test_31_secret')]);
          expect(find.text('Merci, votre bon est en route'), findsOneWidget);
          expect(find.textContaining('alice@example.com'), findsOneWidget);
          expect(find.textContaining('courriers indésirables'), findsOneWidget);
          expectNoOverflow(tester);

          await _tap(tester, find.text('Offrir un autre bon'));
          expect(_cta('Payer 40\u00a0€'), findsOneWidget);
          expect(find.widgetWithText(TextFormField, 'Léa'), findsNothing, reason: 'another voucher starts blank');
        });
      });

      testWidgets('a free amount counts places at the most common adult tariff, the lowest of equals', (tester) async {
        await _onPage(
          size: size,
          makeApi: (_) => GiftVoucherApi(
            rambles: [
              _priced(1, 'Les lichens', inDays: 3, prices: [10]),
              _priced(2, 'Les mousses', inDays: 4, prices: [10]),
              _priced(3, 'Oiseaux du canal', inDays: 5, prices: [20]),
              _priced(4, 'Nuit des chouettes', inDays: 6, prices: [30]),
              _priced(5, 'Arbres remarquables', inDays: 7, prices: [40]),
            ],
          ),
          tester,
          (api) async {
            await _tap(tester, _amount('Autre'));
            await _enter(tester, 'Montant en euros', '35');
            expect(
              find.text(
                'Avec 35\u00a0€, de quoi offrir environ 3 places adultes au tarif le plus courant (10\u00a0€). Les tarifs vont de 10\u00a0€ à 40\u00a0€ par adulte selon la balade.',
              ),
              findsOneWidget,
            );
          },
        );
      });

      testWidgets('coming from a balade, names it by its identifier, even when another title has its tariff', (tester) async {
        await _onPage(
          size: size,
          location: '/bon-cadeau?montant=12&balade=6',
          makeApi: (rambles) => GiftVoucherApi(
            rambles: [
              ...rambles,
              _priced(6, 'Les lichens', inDays: 6, prices: [12]),
            ],
          ),
          tester,
          (api) async {
            expect(find.widgetWithText(TextFormField, '12'), findsOneWidget);
            expect(find.textContaining('Avec 12\u00a0€, de quoi offrir une place adulte sur Les lichens.'), findsOneWidget);
          },
        );
      });

      testWidgets('coming from a balade not found, falls back on the line of a free amount', (tester) async {
        await _onPage(size: size, location: '/bon-cadeau?montant=25&balade=99', tester, (api) async {
          expect(find.widgetWithText(TextFormField, '25'), findsOneWidget);
          expect(find.textContaining('Avec 25\u00a0€, de quoi offrir environ 2 places adultes au tarif le plus courant'), findsOneWidget);
          expect(find.textContaining('Nuit des chouettes'), findsWidgets, reason: 'the programme still lists it');
          expect(find.textContaining('une place adulte sur'), findsNothing);
        });
      });

      testWidgets('the payment and the thanks are pages of their own, going back finding the voucher as composed', (tester) async {
        await _onPage(size: size, location: '/bon-cadeau?montant=25&balade=4', tester, (api) async {
          await _enter(tester, 'Pour qui ? (facultatif)', 'Léa');
          await _fillBuyer(tester);
          await _tap(tester, _cta('Payer 25\u00a0€'));
          expect(currentLocation(tester), '/bon-cadeau/paiement');
          expect(find.text('Plus qu\'à payer'), findsOneWidget);

          await _back(tester);
          expect(currentLocation(tester), startsWith('/bon-cadeau'));
          expect(find.text('Plus qu\'à payer'), findsNothing);
          for (final typed in ['Léa', 'Alice Martin', 'alice@example.com', '25']) {
            expect(find.widgetWithText(TextFormField, typed), findsOneWidget, reason: typed);
          }
          expect(find.textContaining('Avec 25\u00a0€, de quoi offrir une place adulte sur Nuit des chouettes.'), findsOneWidget);

          await _tap(tester, _cta('Payer 25\u00a0€'));
          await _completeCard(tester);
          await _tap(tester, _cta('Payer 25\u00a0€'));
          expect(currentLocation(tester), '/bon-cadeau/merci');
          expect(find.text('Merci, votre bon est en route'), findsOneWidget);

          await _back(tester);
          expect(currentLocation(tester), startsWith('/bon-cadeau'));
          expect(find.text('Merci, votre bon est en route'), findsNothing);
          expect(find.widgetWithText(TextFormField, 'Léa'), findsNothing, reason: 'the voucher paid, another one starts blank');
        });
      });

      testWidgets('the payment and the thanks opened without a voucher lead to the form', (tester) async {
        for (final step in ['/bon-cadeau/paiement', '/bon-cadeau/merci']) {
          await _onPage(size: size, location: step, tester, (api) async {
            expect(currentLocation(tester), '/bon-cadeau', reason: step);
            expect(find.text('Composez votre bon cadeau'), findsOneWidget);
          });
        }
      });

      testWidgets('without a collector, only the form gives way to a notice', (tester) async {
        await _onPage(size: size, makeApi: (rambles) => GiftVoucherApi(rambles: rambles, available: false), tester, (api) async {
          expect(find.textContaining('L\'achat de bons cadeaux est momentanément indisponible'), findsOneWidget);
          expect(fieldNamed('Votre nom'), findsNothing);
          expect(find.textContaining('Passer au paiement'), findsNothing);
          for (final section in ['Offrez une balade nature, ils choisiront la date', 'Comment ça marche ?', 'Questions fréquentes', 'Consultez son solde']) {
            expect(find.text(section), findsOneWidget, reason: section);
          }
        });
      });
    });
  }

  group('the line under the amounts', () {
    testWidgets('changes with the amount chosen, never promising it is enough', (tester) async {
      await _onPage(tester, (api) async {
        await _tap(tester, _amount('20\u00a0€'));
        expect(
          find.text(
            'Avec 20\u00a0€, de quoi offrir une personne (1 adulte) sur 2 des 3 balades au programme. Les tarifs vont de 12\u00a0€ à 25\u00a0€ par adulte selon la balade : $_rule',
          ),
          findsOneWidget,
        );
        expect(_cta('Payer 20\u00a0€'), findsOneWidget);

        await _tap(tester, _amount('70\u00a0€'));
        expect(
          find.text(
            'Avec 70\u00a0€, de quoi offrir une famille (2 adultes et 2 enfants) sur toutes les balades au programme. Les tarifs vont de 12\u00a0€ à 25\u00a0€ par adulte selon la balade : $_rule',
          ),
          findsOneWidget,
        );

        await _tap(tester, _amount('Autre'));
        await _enter(tester, 'Montant en euros', '35');
        expect(
          find.text(
            'Avec 35\u00a0€, de quoi offrir environ 2 places adultes au tarif le plus courant (12\u00a0€). Les tarifs vont de 12\u00a0€ à 25\u00a0€ par adulte selon la balade.',
          ),
          findsOneWidget,
        );
        expect(_cta('Payer 35\u00a0€'), findsOneWidget);
      });
    });

    testWidgets('coming from a balade, names it with its adult tariff as the free amount', (tester) async {
      await _onPage(location: '/bon-cadeau?montant=25&balade=4', tester, (api) async {
        expect(tester.getSemantics(_amount('Autre')), isSemantics(label: 'Autre, de 10\u00a0€ à 300\u00a0€', isSelected: true));
        expect(find.widgetWithText(TextFormField, '25'), findsOneWidget);
        expect(find.textContaining('Avec 25\u00a0€, de quoi offrir une place adulte sur Nuit des chouettes.'), findsOneWidget);
        expect(_cta('Payer 25\u00a0€'), findsOneWidget);
      });
    });

    testWidgets('a tariff in cents coming from a balade is rounded up to whole euros', (tester) async {
      await _onPage(location: '/bon-cadeau?montant=12.5', tester, (api) async {
        expect(find.widgetWithText(TextFormField, '13'), findsOneWidget);
        expect(_cta('Payer 13\u00a0€'), findsOneWidget);
      });
    });

    testWidgets('tells the tariffs of the past season when the programme fails to load', (tester) async {
      await _onPage(makeApi: (rambles) => GiftVoucherApi(rambles: rambles, ramblesFail: true), tester, (api) async {
        expect(find.textContaining('En 2026, 40\u00a0€ offrait par exemple'), findsOneWidget);
        expect(_cta('Payer 40\u00a0€'), findsOneWidget);
      });
    });
  });

  testWidgets('the preview of the voucher follows the beneficiary, the buyer and the message as typed', (tester) async {
    await _onPage(tester, (api) async {
      await _enter(tester, 'Pour qui ? (facultatif)', 'Léa');
      await _enter(tester, 'Votre nom', 'Victor');
      await _enter(tester, 'Votre message (facultatif)', 'Bonne balade !');

      expect(find.text('Pour Léa, de la part de Victor'), findsOneWidget);
      expect(find.text('« Bonne balade ! »'), findsOneWidget);
    });
  });

  testWidgets('« Modifier le bon » goes back to the form as it was filled', (tester) async {
    await _onPage(tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _cta('Payer 40\u00a0€'));
      await _tap(tester, find.text('Modifier le bon'));

      expect(find.widgetWithText(TextFormField, 'Alice Martin'), findsOneWidget);
      expect(_cta('Payer 40\u00a0€'), findsOneWidget);
    });
  });

  testWidgets('a free amount is a whole number of euros from 10 € to 300 €, checked before sending', (tester) async {
    await _onPage(tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _amount('Autre'));

      for (final refused in ['9', '301', '25,50', '12.5', 'abc', '']) {
        await _enter(tester, 'Montant en euros', refused);
        await _tap(tester, _cta('Passer au paiement'));
        expect(find.text('Un nombre entier d\'euros, de 10\u00a0€ à 300\u00a0€'), findsOneWidget, reason: refused);
      }
      expect(api.purchases, isEmpty);

      await _enter(tester, 'Montant en euros', '120');
      await _tap(tester, _cta('Payer 120\u00a0€'));
      expect(api.purchases.single['amount'], 12000);
      expect(_cta('Payer 120\u00a0€'), findsOneWidget);
    });
  });

  testWidgets('the name and a valid email are required', (tester) async {
    await _onPage(tester, (api) async {
      await _enter(tester, 'Votre email', 'alice');
      await _tap(tester, _cta('Payer 40\u00a0€'));

      expect(find.text('Indiquez votre nom'), findsOneWidget);
      expect(find.text('Indiquez un email valide.'), findsOneWidget);
      expect(api.purchases, isEmpty);
    });
  });

  for (final email in ['alice+cadeau@example.com', 'alice@example.photography']) {
    testWidgets('any email the API accepts is accepted, as $email', (tester) async {
      await _onPage(tester, (api) async {
        await _enter(tester, 'Votre nom', 'Alice Martin');
        await _enter(tester, 'Votre email', email);
        await _tap(tester, _cta('Payer 40\u00a0€'));

        expect(api.purchases.single['buyer_email'], email);
      });
    });
  }

  testWidgets('a card payment that does not succeed says so and can be tried again', (tester) async {
    final cards = FakeCardPayments()..outcome = CardPaymentOutcome.notCompleted;
    await _onPage(cards: cards, tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _amount('20\u00a0€'));
      await _tap(tester, _cta('Payer 20\u00a0€'));
      await _completeCard(tester);

      await _tap(tester, _cta('Payer 20\u00a0€'));
      expect(find.textContaining('Le paiement n\'a pas abouti'), findsOneWidget);
      expect(find.text('Merci, votre bon est en route'), findsNothing);

      cards.outcome = CardPaymentOutcome.succeeded;
      await _tap(tester, _cta('Payer 20\u00a0€'));
      expect(find.text('Merci, votre bon est en route'), findsOneWidget);
      expect(cards.paid, hasLength(2));
    });
  });

  testWidgets('a card payment failing says so', (tester) async {
    final cards = FakeCardPayments()..failure = Exception('card_declined');
    await _onPage(cards: cards, tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _cta('Payer 40\u00a0€'));
      await _completeCard(tester);

      await _tap(tester, _cta('Payer 40\u00a0€'));

      expect(find.textContaining('Le paiement a échoué'), findsOneWidget);
      expect(find.text('Merci, votre bon est en route'), findsNothing);
    });
  });

  testWidgets('the purchase refused as unavailable when sent is told', (tester) async {
    await _onPage(makeApi: (rambles) => GiftVoucherApi(rambles: rambles, purchaseRefusal: refusal(409, 'gift_vouchers_unavailable')), tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _cta('Payer 40\u00a0€'));

      expect(find.textContaining('momentanément indisponible'), findsOneWidget);
      expect(find.text('Plus qu\'à payer'), findsNothing);
    });
  });

  testWidgets('too many purchases started from the connection tell to wait, not to check a code', (tester) async {
    await _onPage(makeApi: (rambles) => GiftVoucherApi(rambles: rambles, purchaseRefusal: refusal(429, 'too_many_attempts')), tester, (api) async {
      await _fillBuyer(tester);
      await _tap(tester, _cta('Payer 40\u00a0€'));

      expect(find.textContaining('Trop d\'achats ont été commencés depuis votre connexion'), findsOneWidget);
      expect(find.textContaining('codes'), findsNothing);
      expect(find.text('Plus qu\'à payer'), findsNothing);
    });
  });

  testWidgets('the texts printed on the voucher stop at what fits its page, the message with a counter', (tester) async {
    await _onPage(tester, (api) async {
      expect(find.text('0/300'), findsOneWidget, reason: 'the message tells how much is left');
      await _enter(tester, 'Votre nom', 'n' * 70);
      await _enter(tester, 'Votre email', 'alice@example.com');
      await _enter(tester, 'Pour qui ? (facultatif)', 'b' * 70);
      await _enter(tester, 'Votre message (facultatif)', 'm' * 350);
      expect(find.text('300/300'), findsOneWidget);
      await _tap(tester, _cta('Payer 40\u00a0€'));

      expect(api.purchases.single, {
        'buyer_name': 'n' * 60,
        'buyer_email': 'alice@example.com',
        'amount': 4000,
        'beneficiary_name': 'b' * 60,
        'message': 'm' * 300,
        'newsletter': false,
      });
    });
  });

  for (final (field, label, limit) in [
    ('buyer_name', 'Votre nom', 60),
    ('beneficiary_name', 'Pour qui ? (facultatif)', 60),
    ('message', 'Votre message (facultatif)', 300),
  ]) {
    testWidgets('a $field refused as too long by the API is told on its field', (tester) async {
      await _onPage(
        makeApi: (rambles) => GiftVoucherApi(
          rambles: rambles,
          purchaseRefusal: json({'status': 'invalid request', 'error': '$field is limited to $limit characters'}, status: 400),
        ),
        tester,
        (api) async {
          await _fillBuyer(tester);
          await _tap(tester, _cta('Payer 40\u00a0€'));

          expect(find.descendant(of: fieldNamed(label), matching: find.text('$limit caractères au plus.')), findsOneWidget);
          expect(find.textContaining('Une erreur est survenue'), findsNothing);
        },
      );
    });
  }

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the buyer subscribes to the newsletter with the purchase, by a box under their email unticked at first $name', (tester) async {
      await _onPage(size: size, tester, (api) async {
        final box = find.widgetWithText(CheckboxListTile, 'M\'inscrire à la newsletter qui annonce les balades');
        expect(tester.widget<CheckboxListTile>(box).value, isFalse);
        expect(tester.getTopLeft(box).dy, greaterThan(tester.getTopLeft(fieldNamed('Votre email')).dy));

        await _fillBuyer(tester);
        await _tap(tester, box);
        expect(tester.widget<CheckboxListTile>(box).value, isTrue);
        await _tap(tester, _cta('Payer 40\u00a0€'));

        expect(api.purchases.single['newsletter'], isTrue);
        expect(api.newsletterSubscriptions, isEmpty, reason: 'the API subscribes the buyer once the payment is confirmed');
      });
    });

    testWidgets('« Vous avez reçu un bon ? » offers the newsletter, after the questions and before the balance $name', (tester) async {
      await _onPage(size: size, tester, (api) async {
        const title = 'Vous avez reçu un bon ? Recevez la newsletter qui annonce les balades';
        double top(String text) => tester.getTopLeft(find.text(text)).dy;
        expect([
          top('Questions fréquentes'),
          top(title),
          top('Consultez son solde'),
        ], orderedEquals([top('Questions fréquentes'), top(title), top('Consultez son solde')]..sort()));

        final signup = find.ancestor(of: find.text(title), matching: find.byType(NewsletterSignup));
        final field = find.descendant(of: signup, matching: find.byType(TextFormField));
        await tester.ensureVisible(field);
        await tester.enterText(field, 'lea@example.com');
        await _tap(tester, find.descendant(of: signup, matching: find.text('M\'inscrire')));

        expect(api.newsletterSubscriptions, ['lea@example.com']);
        expect(find.descendant(of: signup, matching: find.text('Vérifiez votre boîte mail pour confirmer votre inscription')), findsOneWidget);
      });
    });
  }

  testWidgets('the names tell what to write and how long they can be', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);
      expect(find.text('Prénom ou nom'), findsOneWidget);
      expect(find.text('0/60'), findsNWidgets(2));
      expect(find.text('0/300'), findsOneWidget);
    });
  });
}
