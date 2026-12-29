import 'package:balade/themes/valeurs.dart';
// Widget for dynamic pricing list
import 'package:balade/features/admin/design/management_field.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/form_validator.dart';
import 'package:flutter/material.dart';

class PricingList extends StatelessWidget {
  const PricingList({super.key, required this.prices, required this.onChanged});

  final List<(TextEditingController, TextEditingController)> prices;
  final Function(List<(TextEditingController, TextEditingController)>) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Tarifs', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Ajouter un tarif',
              onPressed: () {
                final newList = List<(TextEditingController, TextEditingController)>.from(prices)..add((TextEditingController(), TextEditingController()));
                onChanged(newList);
              },
            ),
          ],
        ),
        for (final price in prices) ...[
          Builder(
            builder: (context) {
              final label = ManagementField(
                label: 'Tarif',
                child: TextFormField(controller: price.$1, validator: FormValidator.requiredValidator),
              );
              final amount = ManagementField(
                label: 'Prix (€)',
                child: TextFormField(
                  controller: price.$2,
                  keyboardType: TextInputType.number,
                  validator: (value) => FormValidator.numberValidator(value, isRequired: true),
                ),
              );
              final bin = Column(
                children: [
                  // The room of the name of a field, for the bin to stand on the line of the fields
                  ExcludeSemantics(child: Text('', style: Theme.of(context).textTheme.titleMedium)),
                  const SizedBox(height: Valeurs.espace4),
                  IconButton(
                    icon: const Icon(LucideIcons.trash2),
                    tooltip: 'Supprimer',
                    onPressed: prices.length > 1
                        ? () {
                            final newList = List<(TextEditingController, TextEditingController)>.from(prices)..remove(price);
                            onChanged(newList);
                          }
                        : null,
                  ),
                ],
              );
              return LayoutBuilder(
                // The name of a tariff is long, its price is short; on a phone the name takes a line of its own
                builder: (context, constraints) => constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 360
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          label,
                          const SizedBox(height: Valeurs.espace8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: amount),
                              bin,
                            ],
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: label),
                          const SizedBox(width: Valeurs.espace8),
                          SizedBox(width: MediaQuery.textScalerOf(context).scale(96), child: amount),
                          bin,
                        ],
                      ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
