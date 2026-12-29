import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

enum MessageKind {
  /// Something worked, or is good to know.
  info(Valeurs.couleurVert, LucideIcons.info),
  done(Valeurs.couleurVert, LucideIcons.circleCheck),

  /// A consequence the person does not see coming.
  warning(Valeurs.couleurAvertissement, LucideIcons.triangleAlert),

  /// Something did not work.
  error(Valeurs.couleurErreur, LucideIcons.circleAlert);

  const MessageKind(this.color, this.icon);

  final Color color;
  final IconData icon;
}

/// What just happened, then what to do: a white block outlined in the colour of the message, its icon, a short [title]
/// when there is one, the [message] in ink, and an [action] when there is something to do next. Read out without moving the focus.
class Message extends StatelessWidget {
  const Message(this.message, {super.key, this.kind = MessageKind.info, this.title, this.action});

  final String message;
  final MessageKind kind;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: kind == MessageKind.error || kind == MessageKind.done,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Valeurs.espace16),
        decoration: BoxDecoration(
          color: Valeurs.couleurSurface,
          borderRadius: BorderRadius.circular(Valeurs.coinBloc),
          border: Border.all(color: kind.color, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(kind.icon, color: kind.color),
            const SizedBox(width: Valeurs.espace12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: text.titleMedium?.copyWith(color: kind.color)),
                  Text(message, style: text.bodyMedium),
                  if (action != null)
                    Padding(
                      padding: const EdgeInsets.only(top: Valeurs.espace12),
                      child: action,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Confirms a small gesture at the bottom of the screen, long enough to be read. Never an error.
void showBriefMessage(ScaffoldMessengerState messenger, String message) =>
    messenger.showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 6)));
