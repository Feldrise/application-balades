import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:balade/core/dialogs/dialog_header.dart';
import 'package:balade/themes/screen_helper.dart';

class ClosableDialog extends StatelessWidget {
  const ClosableDialog({super.key, this.title, required this.child, this.actions = const [], this.maxWidth = 670, this.isClosable = true});

  final String? title;
  final Widget child;
  final List<Widget> actions;

  final double maxWidth;

  final bool isClosable;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Dialog(
      constraints: BoxConstraints(minWidth: 280, maxWidth: maxWidth),
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Valeurs.coinBloc)),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        padding: EdgeInsets.symmetric(
          vertical: title != null ? ScreenHelper.instance.horizontalPadding : 20,
          horizontal: ScreenHelper.instance.horizontalPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DialogHeader(title: title, isClosable: isClosable),
            if (title != null) const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(child: child)),
            const SizedBox(height: 20),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: Valeurs.espace8,
              overflowSpacing: Valeurs.espace8,
              children: actions,
            ),
          ],
        ),
      ),
    );
  }
}
