import 'package:balade/core/widgets/loading.dart';
import 'package:balade/features/navigation/public/message.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// What a list shows when it has nothing to show: a title, a sentence, and what to do next.
class ManagementEmptyState extends StatelessWidget {
  const ManagementEmptyState({super.key, required this.title, this.message, this.action});

  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(Valeurs.espace24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: text.titleMedium)),
          if (message != null) ...[const SizedBox(height: Valeurs.espace8), Text(message!, style: text.bodyMedium)],
          if (action != null) ...[const SizedBox(height: Valeurs.espace16), action!],
        ],
      ),
    );
  }
}

/// What could not be loaded, never mistaken for an empty list: what happened, then « Réessayer » when there is a [retry].
class ManagementLoadError extends StatelessWidget {
  const ManagementLoadError({super.key, required this.title, this.message = 'Vérifiez votre connexion puis réessayez.', this.retry});

  final String title;
  final String message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => Message(
    message,
    kind: MessageKind.error,
    title: title,
    action: retry == null ? null : OutlinedButton(onPressed: retry, child: const Text('Réessayer')),
  );
}

/// A list on its way.
class ManagementLoading extends StatelessWidget {
  const ManagementLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(Valeurs.espace48),
    child: Center(child: Loading()),
  );
}
