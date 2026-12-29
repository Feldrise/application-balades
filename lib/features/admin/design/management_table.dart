import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The texts of the tables, smaller than elsewhere so that a day of work holds on a screen: 14 px, 13 px for a heading
/// or a detail.
abstract final class TableText {
  static TextStyle? _style(BuildContext context, double size, FontWeight weight, Color color) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: size, fontWeight: weight, height: 1.4, color: color);

  /// What the row is about: a balade, a booker.
  static TextStyle? name(BuildContext context) => _style(context, Valeurs.texte14, FontWeight.w700, Valeurs.couleurEncre);

  static TextStyle? cell(BuildContext context) => _style(context, Valeurs.texte14, FontWeight.w400, Valeurs.couleurEncre);

  static TextStyle? detail(BuildContext context) => _style(context, Valeurs.texte13, FontWeight.w400, Valeurs.couleurTexteSecond);

  static TextStyle? heading(BuildContext context) => _style(context, Valeurs.texte13, FontWeight.w700, Valeurs.couleurTexteSecond);
}

/// A name or a detail in a cell: one line, or [most], for the rows to stay dense, ended by « … » when it is longer. An
/// address, that nobody guesses from its start, takes the lines it needs, and so does any text once larger than usual.
class CellText extends StatelessWidget {
  const CellText(this.text, {super.key, required this.style, this.most = 1});

  final String text;
  final TextStyle? style;
  final int most;

  @override
  Widget build(BuildContext context) {
    final whole = text.contains('@') || MediaQuery.textScalerOf(context).scale(1) > 1.1;
    return CleanBreaks(
      child: Text(text, style: style, maxLines: whole ? null : most, overflow: whole ? null : TextOverflow.ellipsis),
    );
  }
}

/// A column of a [ManagementTable]: as wide as its [width], that follows the size of the text, or sharing what is left by [flex].
class ManagementColumn {
  const ManagementColumn(this.label, {this.width, this.flex = 1, this.isNumber = false});

  final String label;
  final double? width;
  final int flex;

  /// A number or an amount: aligned to the right.
  final bool isNumber;
}

/// A dense white list named by its [caption]. With [columns] (on desktop) it is a real table, its [rows] made of
/// [ManagementTableRow]s and [ManagementTableGroup]s; without, a list of rows of any kind.
class ManagementTable extends StatelessWidget {
  const ManagementTable({super.key, this.caption, this.trailing, this.columns, this.headings = const {}, required this.rows});

  final String? caption;

  /// On the line of the caption, e.g. the way to more filters.
  final Widget? trailing;
  final List<ManagementColumn>? columns;

  /// What replaces the label of a column in its heading, by index: a sort, a checkbox.
  final Map<int, Widget> headings;
  final List<Widget> rows;

  /// Whether [columns] hold in a [width]: each one without its own keeps enough for a name, at the size of the text.
  static bool fits(BuildContext context, List<ManagementColumn> columns, double width) =>
      MediaQuery.textScalerOf(context).scale(columns.fold(0, (sum, column) => sum + (column.width ?? 160))) + 2 * Valeurs.espace12 <= width;

  @override
  Widget build(BuildContext context) {
    final columns = this.columns;
    final list = Material(
      color: Valeurs.couleurSurface,
      borderRadius: BorderRadius.circular(Valeurs.coinBloc),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (columns != null)
            _Cells(
              columns: columns,
              role: SemanticsRole.columnHeader,
              minHeight: 36,
              cells: [for (final (i, column) in columns.indexed) headings[i] ?? CleanBreaks(child: Text(column.label, style: TableText.heading(context)))],
            ),
          for (final (i, row) in rows.indexed) ...[if (i > 0 || columns != null) const Divider(height: 1), row],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caption != null || trailing != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Valeurs.espace8),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(caption ?? '', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: Valeurs.texte17)),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        columns == null ? list : Semantics(role: SemanticsRole.table, container: true, explicitChildNodes: true, label: caption, child: list),
      ],
    );
  }
}

/// A row of a table, one cell per column. The whole row can be tapped; it is then named by its [label].
/// [below] adds lines under the cells, e.g. the participants of a reservation.
class ManagementTableRow extends StatelessWidget {
  const ManagementTableRow({super.key, required this.columns, required this.cells, this.label, this.onTap, this.selected = false, this.below});

  final List<ManagementColumn> columns;
  final List<Widget> cells;
  final String? label;
  final VoidCallback? onTap;
  final bool selected;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final row = _Cells(columns: columns, cells: cells, role: SemanticsRole.cell, label: label, below: below);
    return ColoredBox(
      color: selected ? Valeurs.couleurFond : Colors.transparent,
      child: onTap == null
          ? row
          : FocusRing(
              gap: -FocusRing.width,
              child: InkWell(onTap: onTap, child: row),
            ),
    );
  }
}

/// A group of a list, « Cette semaine, 2 ».
class ManagementTableGroup extends StatelessWidget {
  const ManagementTableGroup(this.label, {super.key, this.inTable = false});

  final String label;

  /// In a table with columns, the group is one of its rows.
  final bool inTable;

  @override
  Widget build(BuildContext context) {
    final words = Container(
      color: Valeurs.couleurFond,
      padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace12, vertical: Valeurs.espace8),
      child: Text(label, style: TableText.heading(context)),
    );
    if (!inTable) return Semantics(header: true, child: words);
    return Semantics(
      role: SemanticsRole.row,
      container: true,
      explicitChildNodes: true,
      child: Semantics(role: SemanticsRole.cell, container: true, child: words),
    );
  }
}

class _Cells extends StatelessWidget {
  const _Cells({required this.columns, required this.cells, required this.role, this.label, this.below, this.minHeight = 52});

  final List<ManagementColumn> columns;
  final List<Widget> cells;
  final SemanticsRole role;
  final String? label;
  final Widget? below;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    Widget cell(int i) {
      final column = columns[i];
      final content = Semantics(
        role: role,
        container: true,
        explicitChildNodes: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(i == 0 ? 0 : (columns[i - 1].isNumber ? Valeurs.espace24 : Valeurs.espace12), Valeurs.espace4, 0, Valeurs.espace4),
          child: Align(alignment: column.isNumber ? Alignment.centerRight : Alignment.centerLeft, heightFactor: 1, child: cells[i]),
        ),
      );
      return column.width == null
          ? Expanded(flex: column.flex, child: content)
          : SizedBox(width: MediaQuery.textScalerOf(context).scale(column.width!), child: content);
    }

    return Semantics(
      role: SemanticsRole.row,
      label: label,
      explicitChildNodes: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Row(children: [for (var i = 0; i < columns.length; i++) cell(i)]),
            ),
            if (below != null) Semantics(role: SemanticsRole.cell, container: true, explicitChildNodes: true, child: below),
          ],
        ),
      ),
    );
  }
}
