import 'package:flutter/material.dart';

/// Horizontal bars, one row per label.
class BarList extends StatelessWidget {
  final Map<String, int> values;
  const BarList({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.isEmpty ? 1 : entries.first.value;
    return Column(
      children: [
        for (final e in entries.take(6))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                    width: 100,
                    child: Text(e.key, overflow: TextOverflow.ellipsis)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.value / top,
                      minHeight: 14,
                      color: const Color(0xFF2E7D32),
                      backgroundColor: const Color(0xFFE8F5E9),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${e.value}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    );
  }
}

class LineSeries {
  final String label;
  final Color color;
  final List<double> values;
  const LineSeries(this.label, this.color, this.values);
}

/// Line chart, oldest value on the left. Values are evenly spaced.
class LineChart extends StatelessWidget {
  final List<LineSeries> series;
  const LineChart({super.key, required this.series});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          width: double.infinity,
          child: CustomPaint(painter: _LinePainter(series)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            for (final s in series)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 12, height: 12, color: s.color),
                const SizedBox(width: 6),
                Text(s.label, style: const TextStyle(fontSize: 12)),
              ]),
          ],
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<LineSeries> series;
  _LinePainter(this.series);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 44.0;
    const pad = 8.0;
    var top = 1.0;
    for (final s in series) {
      for (final v in s.values) {
        if (v > top) top = v;
      }
    }
    top *= 1.1;
    final height = size.height - pad * 2;
    double y(double v) => pad + height * (1 - v / top);

    final grid = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final value = top * i / 3;
      canvas.drawLine(Offset(left, y(value)), Offset(size.width, y(value)), grid);
      final text = TextPainter(
        text: TextSpan(
            text: value.toStringAsFixed(0),
            style: const TextStyle(fontSize: 10, color: Color(0xFF757575))),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(0, y(value) - text.height / 2));
    }

    for (final s in series) {
      if (s.values.isEmpty) continue;
      final n = s.values.length;
      final width = size.width - left - pad;
      double x(int i) => left + (n == 1 ? width / 2 : width * i / (n - 1));
      final path = Path()..moveTo(x(0), y(s.values[0]));
      final dot = Paint()..color = s.color;
      for (var i = 0; i < n; i++) {
        if (i > 0) path.lineTo(x(i), y(s.values[i]));
        canvas.drawCircle(Offset(x(i), y(s.values[i])), 3, dot);
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = s.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) => true;
}
