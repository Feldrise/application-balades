import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/charte.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The programme of a [month]: the days of balades highlighted in pale green with a dot per balade (dark red when it
/// is full), the past days greyed, arrows to the previous and next month. Touching a day of balades selects it,
/// touching it again goes back to the whole month.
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
      final past = date.isBefore(today);
      final balades = past ? const <Ramble>[] : byDay[day] ?? const <Ramble>[];
      final selected = selectedDay != null && DateUtils.isSameDay(selectedDay, date);
      final number = Text(
        '$day',
        maxLines: 1,
        softWrap: false,
        style: text.labelLarge?.copyWith(
          fontWeight: balades.isNotEmpty ? FontWeight.w900 : FontWeight.w500,
          color: selected ? Charte.surface : (past ? Charte.line : (balades.isNotEmpty ? Charte.shadowGreen : Charte.muted)),
        ),
      );
      final box = Container(
        constraints: const BoxConstraints(minHeight: 44),
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selected ? Charte.shadowGreen : (balades.isNotEmpty ? Charte.paleGreen : null),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            number,
            if (balades.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final ramble in _dotted(balades))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
                      decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? Charte.surface : (ramble.isFull ? Charte.darkRed : Charte.iconGreen)),
                    ),
                ],
              ),
          ],
        ),
      );
      if (balades.isEmpty) return ExcludeSemantics(child: box);

      final full = balades.where((ramble) => ramble.isFull).length;
      final label = [
        DateFormat('EEEE d MMMM', 'fr').format(date),
        balades.length == 1 ? '1 balade' : '${balades.length} balades',
        if (full > 0) balades.length == 1 ? 'complet' : (full == 1 ? '1 complète' : '$full complètes'),
      ].join(', ');
      return Semantics(
        label: label,
        button: true,
        selected: selected,
        excludeSemantics: true,
        child: FocusRing(
          borderRadius: BorderRadius.circular(12),
          gap: 0,
          child: InkWell(borderRadius: BorderRadius.circular(10), onTap: () => onDaySelected(selected ? null : date), child: box),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
      decoration: BoxDecoration(
        color: Charte.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Charte.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mois précédent',
                color: Charte.shadowGreen,
                onPressed: canGoBack ? () => onMonthChanged(DateTime(month.year, month.month - 1)) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                // Shrinks rather than breaking « Novembre » in the middle with a large text.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    capitalized(DateFormat('MMMM yyyy', 'fr').format(month)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    style: text.titleMedium?.copyWith(fontSize: 18),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Mois suivant',
                color: Charte.shadowGreen,
                onPressed: () => onMonthChanged(DateTime(month.year, month.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // The figures of a day fit a cell of about 40 px: they grow with the text up to 150 %, the label of each day
          // telling the whole date anyway.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.5,
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (final letter in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                        Expanded(
                          child: Text(
                            letter,
                            textAlign: TextAlign.center,
                            style: text.labelSmall?.copyWith(color: Charte.muted),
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
          ),
        ],
      ),
    );
  }
}

/// The balades of a day that get a dot, three at most: a full one first, so that its dark red always shows.
List<Ramble> _dotted(List<Ramble> balades) {
  if (balades.length <= 3) return balades;
  final full = balades.where((ramble) => ramble.isFull).firstOrNull;
  return full == null ? balades.take(3).toList() : [full, ...balades.where((ramble) => ramble != full).take(2)];
}
