import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The cover photo of a balade, at the format of its box. Missing, or not loaded, it keeps its place on the light
/// background: the title beside it stays legible.
class RambleCover extends StatelessWidget {
  const RambleCover({super.key, required this.ramble, this.borderRadius = const BorderRadius.all(Radius.circular(Valeurs.coinVignette))});

  final Ramble? ramble;
  final BorderRadius borderRadius;

  static const _placeholder = ColoredBox(color: Valeurs.couleurFond);

  @override
  Widget build(BuildContext context) {
    final url = ramble?.coverUrl;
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
