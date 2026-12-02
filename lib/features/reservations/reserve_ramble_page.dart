import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/ramble/public_ramble_details_page/widgets/ramble_registration_section.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rambleToReserveProvider = FutureProvider.autoDispose.family((ref, int id) => RamblesService.instance.fetchRamble(id));

/// The booking page of a balade `/balades/:id/reserver`, the target of « Réserver » on its page. For now it holds the
/// booking block of the former balade page (counters per tariff, then the reservation sheet); the booking ticket
/// redoes it as the « Qui vient ? » page.
class ReserveRamblePage extends ConsumerWidget {
  const ReserveRamblePage({super.key, required this.rambleId});

  final int rambleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ramble = ref.watch(_rambleToReserveProvider(rambleId));
    return PublicPage(
      children: [
        SizedBox(height: PublicLayout.isWide(context) ? 40 : 24),
        PublicGrid(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ramble.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Text('Cette balade est introuvable.'),
              data: (ramble) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => context.go('/balades/${ramble.id}'),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Retour à la balade'),
                  ),
                  const SizedBox(height: 12),
                  if (ramble.localDate != null) ...[Overline('${dayLong(ramble.localDate!)}, ${ramble.hourText}'), const SizedBox(height: 6)],
                  Text(ramble.title, style: text.titleLarge),
                  const SizedBox(height: 16),
                  Text('Combien êtes-vous ?', style: text.headlineLarge),
                  const SizedBox(height: 20),
                  RambleRegistrationSection(ramble: ramble),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
