import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/ramble/public/widgets/price_oval.dart';
import 'package:balade/themes/charte.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The cyan and pink discs of the gift voucher PDF, used on its preview and its directions only.
const pdfCyan = Color(0xff37dbff);
const pdfPink = Color(0xffffbab6);

/// The dark green of « BON CADEAU » on the PDF.
const _pdfDarkGreen = Color(0xff0e8c19);
const _pdfGrey = Color(0xff6e6e6e);

/// « Pour Léa, de la part de Victor », « Pour Léa », « De la part de Victor », or nothing.
String voucherFromLine({required String beneficiary, required String buyer}) {
  final to = beneficiary.trim(), from = buyer.trim();
  if (to.isEmpty) return from.isEmpty ? '' : 'De la part de $from';
  return from.isEmpty ? 'Pour $to' : 'Pour $to, de la part de $from';
}

/// The end of validity of a voucher bought today: 12 months.
String voucherValidity() {
  final today = clock.now();
  return DateFormat('d MMMM y', 'fr').format(DateTime(today.year + 1, today.month, today.day));
}

/// The preview of a gift voucher, drawn after the ticket of the PDF: the accent green frame, the stub behind dashes
/// with the amount in the oval, « À OFFRIR » askew and the yellow, cyan and pink discs; the logo, « BON CADEAU », who
/// it is for and from, the message, a placeholder code in a cream box and the end of validity.
class VoucherPreview extends StatelessWidget {
  const VoucherPreview({super.key, required this.amount, this.fromLine = '', this.message = '', this.faded = false});

  /// In whole euros.
  final int amount;
  final String fromLine;
  final String message;

  /// The amount is not chosen yet: the oval is faded.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(0.0, 620.0);
        final scale = width / 560;
        double size(double full, double least) => (full * scale).clamp(least, full);
        final stub = width * 0.32;
        final pad = size(26, 12);
        final ink = TextStyle(fontFamily: Charte.lato, color: Charte.ink, height: 1.25);

        return SizedBox(
          width: width,
          child: Container(
            decoration: BoxDecoration(
              color: Charte.surface,
              borderRadius: BorderRadius.circular(size(22, 14)),
              border: Border.all(color: Charte.accentTop, width: size(4, 3)),
              boxShadow: const [BoxShadow(color: Color(0x1f0b2a10), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(pad, pad * 0.85, pad * 0.6, pad * 0.8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppLogo(height: size(40, 24)),
                          ),
                          SizedBox(height: size(10, 6)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'BON CADEAU',
                              style: ink.copyWith(fontSize: size(30, 19), fontWeight: FontWeight.w900, color: _pdfDarkGreen),
                            ),
                          ),
                          if (fromLine.isNotEmpty) ...[
                            SizedBox(height: size(6, 4)),
                            Text(
                              fromLine,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: ink.copyWith(fontSize: size(16, 12.5), fontWeight: FontWeight.w700),
                            ),
                          ],
                          if (message.trim().isNotEmpty) ...[
                            SizedBox(height: size(6, 4)),
                            Text(
                              '« ${message.trim()} »',
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: ink.copyWith(fontFamily: Charte.lora, fontStyle: FontStyle.italic, fontSize: size(14, 11.5)),
                            ),
                          ],
                          SizedBox(height: size(16, 10)),
                          Row(
                            children: [
                              Text(
                                'CODE',
                                style: ink.copyWith(fontSize: size(11, 9), color: _pdfGrey),
                              ),
                              SizedBox(width: size(10, 6)),
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: size(10, 6), vertical: size(6, 4)),
                                  decoration: BoxDecoration(
                                    color: Charte.cream,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Charte.yellow, width: 1.5),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'XXXX-XXXX-XXXX-XXXX',
                                      style: ink.copyWith(fontSize: size(18, 13), fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: size(8, 6)),
                          Text(
                            'Valable jusqu\'au ${voucherValidity()} sur toutes les balades avec paiement en ligne',
                            style: TextStyle(fontFamily: Charte.lora, fontSize: size(12, 10), color: _pdfGrey, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDashedLine(color: Charte.accentTop),
                  SizedBox(
                    width: stub,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(left: stub * 0.12, top: size(26, 14), child: _Disc(Charte.yellow, size(16, 10))),
                        Positioned(right: stub * 0.12, top: size(48, 26), child: _Disc(pdfCyan, size(11, 7))),
                        Positioned(right: stub * 0.2, bottom: size(26, 14), child: _Disc(pdfPink, size(14, 9))),
                        Opacity(
                          opacity: faded ? 0.35 : 1,
                          child: PriceOval(amount: amount.toDouble(), width: stub * 0.82),
                        ),
                        Positioned(
                          left: stub * 0.1,
                          bottom: size(46, 22),
                          child: GiftSticker(fontSize: size(19, 11), angle: 0.16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc(this.color, this.size);

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
