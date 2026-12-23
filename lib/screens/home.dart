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
          label: 'Line map from ${stations[state.from]} '
              'to ${stations[state.to]}',
          child: Container(
            color: Palette.red,
            height: 140,
            child: CustomPaint(painter: _LineMap(state.from, state.to)),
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

  @override
  Widget build(BuildContext context) {
    final matches = [
      for (var i = 0; i < stations.length; i++)
        if (stations[i].toLowerCase().contains(_query.toLowerCase())) i,
    ];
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
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                for (final i in matches)
                  ListRow(
                    title: stations[i],
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).pop(i),
                  ),
                if (matches.isEmpty)
                  const Gutter(
                    top: 20,
                    child: Text('No station matches that name.'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LineMap extends CustomPainter {
  _LineMap(this.from, this.to);

  final int from, to;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = (size.width - 48) / (stations.length - 1);
    Offset at(int i) => Offset(24 + i * gap, 74 - math.sin(i * 0.75) * 26);
    final low = math.min(from, to), high = math.max(from, to);

    void line(int a, int b, Color color) {
      final path = Path()..moveTo(at(a).dx, at(a).dy);
      for (var i = a + 1; i <= b; i++) {
        path.lineTo(at(i).dx, at(i).dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    line(0, stations.length - 1, Palette.redDark);
    line(low, high, Colors.white);
    final white = Paint()..color = Colors.white;
    for (var i = 0; i < stations.length; i++) {
      final isEnd = i == low || i == high;
      canvas.drawCircle(at(i), isEnd ? 12 : 4, white);
      if (isEnd) canvas.drawCircle(at(i), 8, Paint()..color = Palette.plum);
    }

    void label(int i, double dy) {
      final text = TextPainter(
        text: TextSpan(
          text: stations[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (at(i).dx - text.width / 2)
          .clamp(12.0, math.max(12.0, size.width - text.width - 12))
          .toDouble();
      text.paint(canvas, Offset(x, at(i).dy + dy));
    }

    label(low, -34);
    label(high, 16);
  }

  @override
  bool shouldRepaint(_LineMap old) => old.from != from || old.to != to;
}
