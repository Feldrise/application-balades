import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/navigation/public/scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../public/public_app.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';

/// The longest words the form takes: names of 60 characters, a message of 300.
final _name = 'Jean-Baptiste ' * 4 + 'Jean';
final _message = ('Joyeux anniversaire à tous les deux, profitez bien ! ' * 6).substring(0, 300);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('fr');
  });

  for (final (words, amount, beneficiary, buyer, message) in [
    ('short words', 30, 'Camille', 'Léa', 'Joyeux anniversaire, à toi de choisir la date.'),
    ('no words', 30, '', '', ''),
    ('a message of three lines', 30, 'Camille', 'Léa', 'Joyeux anniversaire.\nÀ toi de choisir la date.\nEt la balade.'),
    ('the longest words', 300, _name, _name, _message),
    ('a message of many lines', 300, 'Camille', '', 'Bon\n' * 60),
  ]) {
    // The preview at 320 px, on a phone, and beside the form on a desktop
    for (final width in [288.0, 358.0, 640.0]) {
      testWidgets('$words, $width px wide: everything reads whole, and no word goes over the scene', (tester) async {
        await atTwiceTheText(tester, () async {
          await tester.pumpWidget(
            MaterialApp(
              home: SingleChildScrollView(
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: VoucherPreview(amount: amount, beneficiary: beneficiary, buyer: buyer, message: message),
                  ),
                ),
              ),
            ),
          );
        });

        expectNoOverflow(tester);
        expect(unreadableTexts(tester), isEmpty);
        final voucher = tester.getRect(find.byType(VoucherPreview));
        final scene = [
          for (final asset in [Living.deer.asset, Pose.dos.asset]) tester.getRect(find.image(AssetImage(asset))),
        ];
        for (final text in find.byType(RichText).evaluate()) {
          final finder = find.byElementPredicate((element) => element == text);
          final rect = tester.getRect(finder);
          expect(voucher.expandToInclude(rect), voucher, reason: '${text.widget}');
          // The scene is cut by the stub, which has words of its own
          if (rect.left < voucher.left + 0.73 * width) expect(scene.where(rect.overlaps), isEmpty, reason: '${text.widget}');
        }
      });
    }
  }
}
