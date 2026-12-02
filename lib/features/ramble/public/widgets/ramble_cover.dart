import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The cover photo of a balade, cropped to fill its box, or a pale green box without one.
class RambleCover extends StatelessWidget {
  const RambleCover({super.key, required this.ramble, this.borderRadius = BorderRadius.zero});

  final Ramble ramble;
  final BorderRadius borderRadius;

  static const _placeholder = ColoredBox(
    color: Charte.paleGreen,
    child: Center(child: Icon(Icons.forest_outlined, color: Charte.iconGreen, size: 32)),
  );

  @override
  Widget build(BuildContext context) {
    final url = ramble.coverUrl;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.expand(
        child: url == null
            ? _placeholder
            : Image.network(url, fit: BoxFit.cover, webHtmlElementStrategy: WebHtmlElementStrategy.fallback, errorBuilder: (_, _, _) => _placeholder),
      ),
    );
  }
}

/// The date of a balade in a white pill on its cover: « SAM 19 DÉC ».
class DateStamp extends StatelessWidget {
  const DateStamp({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: Charte.surface, borderRadius: BorderRadius.circular(8)),
      child: Text(
        dayStamp(date),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w900, color: Charte.shadowGreen, letterSpacing: 0.4),
      ),
    );
  }
}
