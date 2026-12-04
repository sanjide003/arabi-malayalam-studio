import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../engine/arabi_malayalam_engine.dart';

class _Stroke {
  final Color color;
  final double width;
  final List<Offset> points;
  bool isDot;
  _Stroke(this.color, this.width, this.points, {this.isDot = true});
}

class HandwritingPad extends StatefulWidget {
  final ValueChanged<String> onInsert;
  final VoidCallback onBackspace;

  const HandwritingPad({
    super.key,
    required this.onInsert,
    required this.onBackspace,
  });

  @override
  State<HandwritingPad> createState() => _HandwritingPadState();
}

class _HandwritingPadState extends State<HandwritingPad> {
  final List<_Stroke> _strokes = [];
  bool _letterMode = true;
  Color _inkColor = const Color(0xFF064E3B);
  double _brushSize = 5.0;
  List<(String, String)> _candidates = [];
  int? _activePointer;

  static const List<Color> _palette = [
    Color(0xFF064E3B),
    Color(0xFF1C1917),
    Color(0xFF1D4ED8),
    Color(0xFFB45309),
  ];

  static const List<(String, String, String)> _quickMarks = [
    (ArabiMalayalamEngine.fatha, 'ـَ', 'a'),
    (ArabiMalayalamEngine.kasra, 'ـِ', 'i'),
    (ArabiMalayalamEngine.damma, 'ـُ', 'u'),
    (ArabiMalayalamEngine.shortE, 'ـٚ', 'e'),
    (ArabiMalayalamEngine.shortO, 'ـٗ', 'o'),
    (ArabiMalayalamEngine.sukun, 'ـْ', 'stop'),
    (ArabiMalayalamEngine.shadda, 'ـّ', 'dbl'),
  ];

  void _classifyStrokes() {
    if (!_letterMode || _strokes.isEmpty) {
      setState(() => _candidates = []);
      return;
    }

    final dotCount = _strokes.where((s) => s.isDot).length;
    final bodyStrokes = _strokes.where((s) => !s.isDot).toList();
    final source = bodyStrokes.isNotEmpty ? bodyStrokes : _strokes;
    final allPts = source.expand((s) => s.points).toList();
    if (allPts.isEmpty) return;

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
    final midY = (minY + maxY) / 2.0;

    int dotsAbove = 0;
    int dotsBelow = 0;
    for (final d in _strokes.where((s) => s.isDot)) {
      if (d.points.first.dy < midY) {
        dotsAbove++;
      } else {
        dotsBelow++;
      }
    }

    List<(String, String)> result;

    if (dotCount >= 3 && dotsBelow >= 3 && dotsAbove >= 1) {
      result = [('ڿَ', 'nja'), ('چَ', 'cha'), ('پَ', 'pa'), ('ۺَ', 'Sha')];
    } else if (dotCount >= 3 && dotsBelow >= 2) {
      result = [('پَ', 'pa'), ('چَ', 'cha'), ('ڿَ', 'nja'), ('پَھ', 'pha')];
    } else if (dotCount >= 3 && dotsAbove >= 2) {
      result = [('شَ', 'sha'), ('ژَ', 'zha'), ('ۺَ', 'Sha'), ('ثَ', 'th')];
    } else if (dotCount == 2 && dotsAbove >= 1) {
      result = [('تَ', 'tha'), ('ڗَ', 'Da'), ('قَ', 'qa'), ('تَھ', 'thha')];
    } else if (dotCount == 2 && dotsBelow >= 1) {
      result = [('يَ', 'ya'), ('پَ', 'pa'), ('بَ', 'ba')];
    } else if (dotCount == 1 && dotsBelow == 1) {
      result = [('بَ', 'ba'), ('ڊَ', 'Ta'), ('ڔَ', 'ra'), ('ڹَ', 'Na'), ('جَ', 'ja')];
    } else if (dotCount == 1 && dotsAbove == 1) {
      result = [('نَ', 'na'), ('ضَ', 'La'), ('غَ', 'nga'), ('فَ', 'fa'), ('زَ', 'za')];
    } else if (bodyStrokes.length == 1 && ratio < 0.45) {
      result = [('ا', 'aa'), ('اَ', 'a'), ('لَ', 'la'), ('ڔَ', 'ra'), ('رَ', 'Ra')];
    } else if (bodyStrokes.length == 1 && ratio > 1.75) {
      result = [('سَ', 'sa'), ('بَ', 'ba'), ('تَ', 'tha'), ('کَ', 'ka'), ('دَ', 'da')];
    } else if (bodyStrokes.length >= 2) {
      result = [('کَ', 'ka'), ('گَ', 'ga'), ('کَھ', 'kha'), ('گَھ', 'gha'), ('بَھ', 'bha')];
    } else {
      final first = source.first.points.first;
      final last = source.last.points.last;
      final isClosed = (last - first).distance < max(w, h) * 0.38;
      if (isClosed) {
        result = [('مَ', 'ma'), ('وَ', 'va'), ('هَ', 'ha'), ('اٗ', 'o'), ('دَ', 'da')];
      } else {
        result = [('دَ', 'da'), ('رَ', 'Ra'), ('کَ', 'ka'), ('لَ', 'la'), ('سَ', 'sa'), ('حَ', 'ha')];
      }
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
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('Letter Pad', style: TextStyle(fontSize: 11))),
                    ButtonSegment(value: false, label: Text('Freehand', style: TextStyle(fontSize: 11))),
                  ],
                  selected: {_letterMode},
                  onSelectionChanged: (v) {
                    setState(() => _letterMode = v.first);
                    _classifyStrokes();
                  },
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _palette.map((c) {
                    final selected = _inkColor == c;
                    return GestureDetector(
                      onTap: () => setState(() => _inkColor = c),
                      child: Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(left: 5),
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
              const SizedBox(height: 8),
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: _candidates.isEmpty
                    ? const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Draw a letter and tap dots (nuqta) — suggestions appear here',
                          style: TextStyle(fontSize: 11, color: Color(0xFF57534E)),
                        ),
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _candidates.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final cand = _candidates[idx];
                          return Center(
                            child: ActionChip(
                              backgroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    cand.$1,
                                    style: GoogleFonts.notoNaskhArabic(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF064E3B),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(cand.$2, style: const TextStyle(fontSize: 10)),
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
                        },
                      ),
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 180),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAF9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF059669), width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      if (_activePointer != null) return;
                      _activePointer = e.pointer;
                      setState(() {
                        _strokes.add(_Stroke(_inkColor, _brushSize, [e.localPosition], isDot: true));
                      });
                    },
                    onPointerMove: (e) {
                      if (_activePointer != e.pointer || _strokes.isEmpty) return;
                      final s = _strokes.last;
                      setState(() {
                        s.points.add(e.localPosition);
                        if ((e.localPosition - s.points.first).distance > 8.0) {
                          s.isDot = false;
                        }
                      });
                    },
                    onPointerUp: (e) {
                      if (_activePointer != e.pointer) return;
                      _activePointer = null;
                      _classifyStrokes();
                    },
                    onPointerCancel: (e) {
                      if (_activePointer == e.pointer) _activePointer = null;
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _HandwritingPainter(_strokes)),
                        if (_strokes.isEmpty)
                          const Center(
                            child: Text(
                              'Draw letters or tap to place dots (nuqta)',
                              style: TextStyle(color: Color(0xFFA8A29E), fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: _quickMarks.map((m) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => widget.onInsert(m.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                m.$2,
                                style: GoogleFonts.notoNaskhArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF78350F),
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                m.$3,
                                style: const TextStyle(fontSize: 9, color: Color(0xFFB45309)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Slider(
                    value: _brushSize,
                    min: 2.5,
                    max: 11,
                    activeColor: const Color(0xFF064E3B),
                    onChanged: (v) => setState(() => _brushSize = v),
                  ),
                ),
                const Spacer(),
                IconButton.outlined(
                  tooltip: 'Undo stroke',
                  icon: const Icon(Icons.undo, size: 18),
                  onPressed: _strokes.isEmpty
                      ? null
                      : () {
                          setState(() {
                            _strokes.removeLast();
                          });
                          _classifyStrokes();
                        },
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: () => setState(() {
                    _strokes.clear();
                    _candidates = [];
                  }),
                  child: const Text('Clear', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 4),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: () => widget.onInsert(' '),
                  child: const Text('Space', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  tooltip: 'Backspace',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFEE2E2),
                    foregroundColor: const Color(0xFF991B1B),
                  ),
                  icon: const Icon(Icons.backspace_outlined, size: 17),
                  onPressed: widget.onBackspace,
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
    canvas.drawLine(Offset(0, size.height * 0.72), Offset(size.width, size.height * 0.72), guidePaint);

    for (final s in strokes) {
      if (s.points.isEmpty) continue;
      if (s.isDot) {
        final dotPaint = Paint()
          ..color = s.color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(s.points.first, max(s.width * 0.75, 3.8), dotPaint);
        continue;
      }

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
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HandwritingPainter oldDelegate) => true;
}
