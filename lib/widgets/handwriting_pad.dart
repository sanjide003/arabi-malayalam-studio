import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class _Stroke {
  final Color color;
  final double width;
  final List<Offset> points;
  _Stroke(this.color, this.width, this.points);
}

class HandwritingPad extends StatefulWidget {
  final ValueChanged<String> onInsert;
  const HandwritingPad({super.key, required this.onInsert});

  @override
  State<HandwritingPad> createState() => _HandwritingPadState();
}

class _HandwritingPadState extends State<HandwritingPad> {
  final List<_Stroke> _strokes = [];
  bool _letterMode = true;
  Color _inkColor = const Color(0xFF064E3B);
  double _brushSize = 4.5;
  List<(String, String)> _candidates = [];

  static const List<Color> _palette = [
    Color(0xFF064E3B),
    Color(0xFF1C1917),
    Color(0xFF1D4ED8),
    Color(0xFFB45309),
  ];

  void _classifyStrokes() {
    if (!_letterMode || _strokes.isEmpty) return;
    final allPts = _strokes.expand((s) => s.points).toList();
    if (allPts.length < 2) return;

    double minX = double.infinity, maxX = -double.infinity;
    double minY = double.infinity, maxY = -double.infinity;
    for (final p in allPts) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }

    final w = max(maxX - minX, 1.0);
    final h = max(maxY - minY, 1.0);
    final ratio = w / h;
    final count = _strokes.length;
    final first = _strokes.first.points.first;
    final last = _strokes.last.points.last;
    final dist = (last - first).distance;
    final isClosed = dist < max(w, h) * 0.35;

    List<(String, String)> result;
    if (count == 1 && ratio < 0.42) {
      result = [('ا', 'aa'), ('لَ', 'la'), ('ڔَ', 'ra'), ('رَ', 'Ra'), ('اَ', 'a')];
    } else if (count == 1 && ratio > 1.85) {
      result = [('بَ', 'ba'), ('پَ', 'pa'), ('تَ', 'tha'), ('سَ', 'sa'), ('نَ', 'na')];
    } else if (isClosed && count == 1) {
      result = [('مَ', 'ma'), ('وَ', 'va'), ('هَ', 'ha'), ('اٗ', 'o'), ('دَ', 'da')];
    } else if (count == 2) {
      result = [('کَ', 'ka'), ('تَ', 'tha'), ('نَ', 'na'), ('يَ', 'ya'), ('ڊَ', 'Ta'), ('کَھ', 'kha')];
    } else if (count >= 3) {
      result = [('پَ', 'pa'), ('چَ', 'cha'), ('شَ', 'sha'), ('ۺَ', 'Sha'), ('ژَ', 'zha'), ('ڿَ', 'nja')];
    } else {
      result = [('کَ', 'ka'), ('گَ', 'ga'), ('جَ', 'ja'), ('ضَ', 'La'), ('ڹَ', 'Na'), ('غَ', 'nga')];
    }
    setState(() => _candidates = result);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7E5E4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Letter Pad', style: TextStyle(fontSize: 12))),
                    ButtonSegment(value: false, label: Text('Freehand', style: TextStyle(fontSize: 12))),
                  ],
                  selected: {_letterMode},
                  onSelectionChanged: (v) => setState(() => _letterMode = v.first),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _palette.map((c) {
                    final selected = _inkColor == c;
                    return GestureDetector(
                      onTap: () => setState(() => _inkColor = c),
                      child: Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(left: 6),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: selected ? Border.all(color: Colors.amber, width: 2.5) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            if (_letterMode) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: _candidates.isEmpty
                    ? const Text(
                        'Draw a letter below to see Arabi-Malayalam suggestions...',
                        style: TextStyle(fontSize: 12, color: Color(0xFF57534E)),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _candidates.map((cand) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ActionChip(
                                backgroundColor: Colors.white,
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      cand.$1,
                                      style: GoogleFonts.notoNaskhArabic(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF064E3B),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(cand.$2, style: const TextStyle(fontSize: 11)),
                                  ],
                                ),
                                onPressed: () {
                                  widget.onInsert(cand.$1);
                                  setState(() {
                                    _strokes.clear();
                                    _candidates = [];
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              height: 230,
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAF9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF6EE7B7), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: GestureDetector(
                  onPanStart: (d) {
                    setState(() {
                      _strokes.add(_Stroke(_inkColor, _brushSize, [d.localPosition]));
                    });
                  },
                  onPanUpdate: (d) {
                    setState(() {
                      _strokes.last.points.add(d.localPosition);
                    });
                  },
                  onPanEnd: (_) => _classifyStrokes(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: _HandwritingPainter(_strokes)),
                      if (_strokes.isEmpty)
                        const Center(
                          child: Text(
                            'Write here with your finger or stylus',
                            style: TextStyle(color: Color(0xFFA8A29E), fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Pen', style: TextStyle(fontSize: 12, color: Color(0xFF57534E))),
                Expanded(
                  child: Slider(
                    value: _brushSize,
                    min: 2,
                    max: 12,
                    activeColor: const Color(0xFF064E3B),
                    onChanged: (v) => setState(() => _brushSize = v),
                  ),
                ),
                OutlinedButton(
                  onPressed: _strokes.isEmpty
                      ? null
                      : () => setState(() {
                            _strokes.removeLast();
                            if (_strokes.isEmpty) _candidates = [];
                          }),
                  child: const Text('Undo', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: () => setState(() {
                    _strokes.clear();
                    _candidates = [];
                  }),
                  child: const Text('Clear', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 6),
                FilledButton.tonal(
                  onPressed: () => widget.onInsert(' '),
                  child: const Text('Space', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HandwritingPainter extends CustomPainter {
  final List<_Stroke> strokes;
  _HandwritingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = const Color(0x18064E3B)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), guidePaint);
    canvas.drawLine(Offset(0, size.height * 0.75), Offset(size.width, size.height * 0.75), guidePaint);

    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (int i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx, s.points[i].dy);
      }
      if (s.points.length == 1) {
        path.lineTo(s.points.first.dx + 0.5, s.points.first.dy + 0.5);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HandwritingPainter oldDelegate) => true;
}
