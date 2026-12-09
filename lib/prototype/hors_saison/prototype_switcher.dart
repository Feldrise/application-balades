// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Barre flottante pour passer d'une variante à l'autre.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrototypeSwitcher extends StatefulWidget {
  const PrototypeSwitcher({super.key, required this.labels, required this.current, required this.onChanged, this.caption});

  final List<String> labels;
  final int current;
  final ValueChanged<int> onChanged;
  final String? caption;

  @override
  State<PrototypeSwitcher> createState() => _PrototypeSwitcherState();
}

class _PrototypeSwitcherState extends State<PrototypeSwitcher> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final focused = FocusManager.instance.primaryFocus?.context?.widget;
    if (focused is EditableText) return false;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _go(-1);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _go(1);
      return true;
    }
    return false;
  }

  void _go(int delta) {
    final n = widget.labels.length;
    widget.onChanged((widget.current + delta + n) % n);
  }

  @override
  Widget build(BuildContext context) {
    if (kReleaseMode) return const SizedBox.shrink();
    const style = TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.w600, decoration: TextDecoration.none);
    return Material(
      color: const Color(0xff111827),
      elevation: 12,
      shape: const StadiumBorder(side: BorderSide(color: Color(0xfff472b6), width: 2)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(onPressed: () => _go(-1), icon: const Icon(Icons.chevron_left, color: Colors.white), tooltip: '← précédente'),
                ConstrainedBox(constraints: const BoxConstraints(minWidth: 180), child: Text(widget.labels[widget.current], style: style, textAlign: TextAlign.center)),
                IconButton(onPressed: () => _go(1), icon: const Icon(Icons.chevron_right, color: Colors.white), tooltip: 'suivante →'),
              ],
            ),
            if (widget.caption != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(widget.caption!, style: style.copyWith(fontSize: 10.5, fontWeight: FontWeight.w400, color: Colors.white70), textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
