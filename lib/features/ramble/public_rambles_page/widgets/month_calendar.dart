import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The programme of a [month]: only the days of balades can be touched, in bold ink on the light background, outlined in red
/// dashes when everything is full that day; arrows to the previous and next month. Touching a day selects it, touching
/// it again goes back to the whole month.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.rambles,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onMonthChanged,
  });

  /// The first day of the month shown.
  final DateTime month;
  final List<Ramble> rambles;
  final DateTime? selectedDay;

  /// Called with the day touched, or null to go back to the whole month.
  final ValueChanged<DateTime?> onDaySelected;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateTime(month.year, month.month).weekday - 1;
    final today = DateUtils.dateOnly(clock.now());
    // No month before the current one: its days are all past, without balades.
    final canGoBack = DateTime(month.year, month.month).isAfter(DateTime(today.year, today.month));
    final byDay = <int, List<Ramble>>{};
    for (final ramble in rambles) {
      final date = ramble.localDate;
      if (date != null && date.year == month.year && date.month == month.month) byDay.putIfAbsent(date.day, () => []).add(ramble);
    }

    Widget cell(int day) {
      final date = DateTime(month.year, month.month, day);
      final balades = date.isBefore(today) ? const <Ramble>[] : byDay[day] ?? const <Ramble>[];
      final selected = selectedDay != null && DateUtils.isSameDay(selectedDay, date);
      final full = balades.where((ramble) => ramble.isFull).length;
      final allFull = balades.isNotEmpty && full == balades.length;
      final number = Text('$day', maxLines: 1, softWrap: false);
      if (balades.isEmpty) {
        return ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              heightFactor: 1,
              child: DefaultTextStyle.merge(style: text.bodySmall, child: number),
            ),
          ),
        );
      }

      final color = allFull ? Valeurs.couleurErreur : Valeurs.couleurVert;
      const corners = BorderRadius.all(Radius.circular(Valeurs.coinVignette));
      final label = [
        dayInSentence(date),
        balades.length == 1 ? '1 balade' : '${balades.length} balades',
        if (full > 0) full == 1 ? (balades.length == 1 ? 'complète' : '1 complète') : '$full complètes',
      ].join(', ');
      return Semantics(
        label: label,
        container: true,
        button: true,
        selected: selected,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: FocusRing(
            borderRadius: corners,
            gap: 0,
            child: Material(
              color: selected
                  ? color
                  : allFull
                  ? Colors.transparent
                  : Valeurs.couleurFond,
              shape: allFull && !selected
                  ? DashedRectangleBorder(
                      borderRadius: corners,
                      side: BorderSide(color: color, width: 2),
                    )
                  : const RoundedRectangleBorder(borderRadius: corners),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onDaySelected(selected ? null : date),
                child: ExcludeSemantics(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Valeurs.pageCible),
                    child: Center(
                      heightFactor: 1,
                      child: DefaultTextStyle.merge(
                        style: text.labelMedium?.copyWith(fontWeight: FontWeight.w900, color: selected ? Valeurs.couleurSurface : Valeurs.couleurEncre),
                        child: number,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final someFull = byDay.entries.any((day) => !DateTime(month.year, month.month, day.key).isBefore(today) && day.value.every((ramble) => ramble.isFull));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mois précédent',
              onPressed: canGoBack ? () => onMonthChanged(DateTime(month.year, month.month - 1)) : null,
              icon: const Icon(LucideIcons.chevronLeft),
            ),
            Expanded(
              // The year goes under the month with a large text
              child: CleanBreaks(
                child: Text(capitalized(DateFormat('MMMM yyyy', 'fr').format(month)), textAlign: TextAlign.center, style: text.titleMedium),
              ),
            ),
            IconButton(
              tooltip: 'Mois suivant',
              onPressed: () => onMonthChanged(DateTime(month.year, month.month + 1)),
              icon: const Icon(LucideIcons.chevronRight),
            ),
          ],
        ),
        Column(
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final letter in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                    Expanded(
                      child: Text(
                        letter,
                        textAlign: TextAlign.center,
                        style: text.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var week = 0; week * 7 < offset + days; week++)
              Row(
                children: [
                  for (var weekday = 0; weekday < 7; weekday++)
                    Expanded(
                      child: switch (week * 7 + weekday - offset + 1) {
                        final day when day >= 1 && day <= days => cell(day),
                        _ => const SizedBox(height: 48),
                      },
                    ),
                ],
              ),
          ],
        ),
        // Dashes tell a full day: their meaning is written when there is one
        if (someFull)
          Padding(
            padding: const EdgeInsets.only(top: Valeurs.espace4),
            child: Text('En tirets : complet, avec liste d\'attente.', style: text.labelSmall),
          ),
      ],
    );
  }
}
