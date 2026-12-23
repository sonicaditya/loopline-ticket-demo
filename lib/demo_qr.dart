import 'package:flutter/material.dart';

import 'palette.dart';

/// Encodes: LOOPLINE DEMO TICKET. NOT VALID FOR TRAVEL.
const _rows = [
  '#######..#..###.#..#.##...#######',
  '#.....#..###...#...##...#.#.....#',
  '#.###.#.##...#.######..#..#.###.#',
  '#.###.#.#.######..#.####..#.###.#',
  '#.###.#..#.#.##.#..##..##.#.###.#',
  '#.....#....###..#.#.#.##..#.....#',
  '#######.#.#.#.#.#.#.#.#.#.#######',
  '.........#..#####.#..##.#........',
  '...##.##...##.#..#.###.......##..',
  '#..###.##..####...########.#.#.#.',
  '.....###.##.#.#.#...#.#...###.###',
  '...#.#..##...#.#.##.###.###.##.#.',
  '..##..##...##..##.#..#..####.#.##',
  '...###.....#..#..#.#...#.##.##...',
  '.##.#.#.#..#..##...#####..#..#.##',
  '####...#.#..#.#....##..#.##...###',
  '.#..###.######.#.#..#####.##.####',
  '.....#.#...#.####.#.#..#.##.#....',
  '#..##.#.#.#.#..#..#..##.##...####',
  '##.#....####.##...##..#.#####...#',
  '.#.#.##..#.##.##.##.###.##.#.##.#',
  '#...#..#.#..####...#......#...##.',
  '#.###.#..#.#.###..#.#.#.#.#..#..#',
  '#..###.##.#.#.#..####......###.#.',
  '####.##.#.####..#..###..#####.#..',
  '........####.#..##......#...##..#',
  '#######.#.###..##########.#.##.##',
  '#.....#.........#.#.....#...#..##',
  '#.###.#.###....###..##..######..#',
  '#.###.#.##.#.#.##.#....#.##..#.#.',
  '#.###.#..###.###.####...##.#.#.##',
  '#.....#.....##.#...####...#....#.',
  '#######......#.#######..#..#..##.',
];

class DemoQr extends StatelessWidget {
  const DemoQr({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Demo QR code',
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const CustomPaint(painter: _QrPainter()),
        ),
      );
}

class _QrPainter extends CustomPainter {
  const _QrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _rows.length;
    final dark = Paint()
      ..color = const Color(0xFF2B1420)
      ..isAntiAlias = false;
    for (var y = 0; y < _rows.length; y++) {
      for (var x = 0; x < _rows[y].length; x++) {
        if (_rows[y][x] == '#') {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell, cell),
            dark,
          );
        }
      }
    }
    final centre = size.center(Offset.zero);
    canvas.drawRect(
      Rect.fromCenter(center: centre, width: cell * 10, height: cell * 4),
      Paint()..color = Colors.white,
    );
    final label = TextPainter(
      text: TextSpan(
        text: 'DEMO',
        style: TextStyle(
          color: Palette.redDark,
          fontSize: cell * 3.2,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      centre - Offset(label.width / 2, label.height / 2),
    );
  }

  @override
  bool shouldRepaint(_QrPainter old) => false;
}
