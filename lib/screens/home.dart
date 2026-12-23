import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../palette.dart';
import '../state.dart';
import '../widgets.dart';
import 'options.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.nav});

  final Widget nav;

  void _openOptions(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const OptionsScreen()),
      );

  Future<void> _pick(BuildContext context, AppState state, bool isFrom) async {
    final station = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.of(context).background,
      builder: (_) => StationPicker(isFrom: isFrom),
    );
    if (station != null) {
      state.chooseStation(isFrom: isFrom, station: station);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final palette = Palette.of(context);
    return AppPage(
      title: 'Loopline',
      subtitle: 'Where are you going?',
      canGoBack: false,
      bottom: nav,
      children: [
        Semantics(
          label: 'Route map from ${stations[state.from]} '
              'to ${stations[state.to]}',
          child: Container(
            color: Palette.red,
            height: 140,
            child: CustomPaint(painter: _LineMap(state.route)),
          ),
        ),
        const SizedBox(height: 18),
        Choices(
          options: const ['Single tickets', 'Passes'],
          selected: state.isPass ? 'Passes' : 'Single tickets',
          onSelected: (v) => state.update(() => state.isPass = v == 'Passes'),
        ),
        Gutter(
          top: 14,
          child: Material(
            color: palette.background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: palette.line, width: 1.5),
            ),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Column(
                  children: [
                    _StationField(
                      label: 'From',
                      name: stations[state.from],
                      onTap: () => _pick(context, state, true),
                    ),
                    Divider(height: 1.5, thickness: 1.5, color: palette.line),
                    _StationField(
                      label: 'To',
                      name: stations[state.to],
                      onTap: () => _pick(context, state, false),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: IconButton.filled(
                    tooltip: 'Swap stations',
                    onPressed: state.swap,
                    style: IconButton.styleFrom(
                      backgroundColor: Palette.red,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.swap_vert),
                  ),
                ),
              ],
            ),
          ),
        ),
        Gutter(
          top: 18,
          child: PrimaryButton(
            'Continue',
            onPressed: () => _openOptions(context),
          ),
        ),
        const SectionTitle('Recent trips'),
        for (final r in state.recent)
          ListRow(
            title: '${stations[r.from]} to ${stations[r.to]}',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              state.update(() {
                state.from = r.from;
                state.to = r.to;
              });
              _openOptions(context);
            },
          ),
      ],
    );
  }
}

class _StationField extends StatelessWidget {
  const _StationField({
    required this.label,
    required this.name,
    required this.onTap,
  });

  final String label, name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 12, 76, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 14, color: palette.muted)),
            Text(
              name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StationPicker extends StatefulWidget {
  const StationPicker({super.key, required this.isFrom});

  final bool isFrom;

  @override
  State<StationPicker> createState() => _StationPickerState();
}

class _StationPickerState extends State<StationPicker> {
  String _query = '';
  String? _group;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final all = _group == null
        ? (List.generate(stations.length, (i) => i)
          ..sort((a, b) => stations[a].compareTo(stations[b])))
        : stationsIn(_group!);
    final found = all.where((i) => stationMatches(i, _query)).toList();
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(widget.isFrom ? 'Travel from' : 'Travel to'),
          Gutter(
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search stations',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: Row(
              children: [
                for (final group in [null, ...lineGroups])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(group ?? 'All'),
                      selected: _group == group,
                      showCheckmark: false,
                      selectedColor: Palette.plum,
                      labelStyle: TextStyle(
                        color: _group == group ? Colors.white : palette.ink,
                      ),
                      onSelected: (_) => setState(() => _group = group),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? const Gutter(
                    top: 20,
                    child: Text('No station matches that name.'),
                  )
                : ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (context, i) => ListRow(
                      title: stations[found[i]],
                      subtitle: linesAt(found[i]),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).pop(found[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Draws the chosen route, with a ring at each change of train.
class _LineMap extends CustomPainter {
  _LineMap(this.route);

  final TrainRoute route;

  @override
  void paint(Canvas canvas, Size size) {
    final path = route.path;
    if (path.length < 2) return;
    final last = path.length - 1;
    Offset at(double t) =>
        Offset(40 + t * (size.width - 80), 74 - math.sin(t * 5.5) * 24);

    final curve = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 60; i++) {
      curve.lineTo(at(i / 60).dx, at(i / 60).dy);
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final white = Paint()..color = Colors.white;
    final plum = Paint()..color = Palette.plum;
    final dot = last > 30 ? 1.5 : 3.0;
    for (var i = 0; i <= last; i++) {
      final p = at(i / last);
      if (i == 0 || i == last) {
        canvas.drawCircle(p, 12, white);
        canvas.drawCircle(p, 8, plum);
      } else if (route.changes.contains(path[i])) {
        canvas.drawCircle(p, 9, white);
        canvas.drawCircle(p, 5, plum);
      } else {
        canvas.drawCircle(p, dot, Paint()..color = Palette.red);
      }
    }

    void label(String name, Offset p, double dy) {
      final text = TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (p.dx - text.width / 2)
          .clamp(20.0, math.max(20.0, size.width - text.width - 20))
          .toDouble();
      text.paint(canvas, Offset(x, p.dy + dy));
    }

    label(stations[path.first], at(0), 18);
    label(stations[path.last], at(1), -36);
  }

  @override
  bool shouldRepaint(_LineMap old) => old.route != route;
}
