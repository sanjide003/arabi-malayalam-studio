import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../engine/arabi_malayalam_engine.dart';
import '../engine/handwriting_classifier.dart';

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
  static const Color _blackInk = Color(0xFF111827);

  final List<Stroke> _strokes = [];
  double _brushSize = 5.0;
  List<HandwritingCandidate> _candidates = [];
  String _primaryWord = '';
  bool _isWordMatch = false;
  String _lastInserted = '';
  int? _activePointer;

  static const List<(String, String, String)> _quickMarks = [
    (ArabiMalayalamEngine.fatha, 'ـَ', 'a'),
    (ArabiMalayalamEngine.kasra, 'ـِ', 'i'),
    (ArabiMalayalamEngine.damma, 'ـُ', 'u'),
    (ArabiMalayalamEngine.shortE, 'ـٚ', 'e'),
    (ArabiMalayalamEngine.shortO, 'ـٗ', 'o'),
    (ArabiMalayalamEngine.sukun, 'ـْ', 'stop'),
    (ArabiMalayalamEngine.shadda, 'ـّ', 'dbl'),
  ];

  void _clearPad() {
    setState(() {
      _strokes.clear();
      _candidates = [];
      _primaryWord = '';
      _isWordMatch = false;
    });
  }

  void _commitText(String text, {bool addSpace = false}) {
    if (text.isEmpty) return;
    widget.onInsert(addSpace ? '$text ' : text);
    setState(() => _lastInserted = text);
    _clearPad();
  }

  void _runRecognition() {
    if (_strokes.isEmpty) {
      setState(() {
        _candidates = [];
        _primaryWord = '';
        _isWordMatch = false;
      });
      return;
    }

    final result = HandwritingWordRecognizer.recognizeWord(_strokes);
    setState(() {
      _candidates = result.candidates;
      _primaryWord = result.primaryWord;
      _isWordMatch = result.glyphCount >= 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _primaryWord.isNotEmpty
        ? 'Ready: "$_primaryWord"'
        : _lastInserted.isNotEmpty
            ? 'Inserted "$_lastInserted"'
            : 'Draw below, then tap Insert Text';

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7E5E4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Row: Status + Primary Insert CTA
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Word Handwriting Pad',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                      Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF78716C)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                FilledButton.icon(
                  onPressed: _primaryWord.isEmpty
                      ? null
                      : () => _commitText(_primaryWord, addSpace: _isWordMatch),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF064E3B),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 38),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 15),
                  label: Text(
                    _primaryWord.isEmpty ? 'Insert Text' : 'Insert "$_primaryWord"',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Top Action Controls + Pen Size
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Undo stroke',
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.undo_rounded, size: 17),
                  onPressed: _strokes.isEmpty
                      ? null
                      : () {
                          setState(() => _strokes.removeLast());
                          _runRecognition();
                        },
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: _clearPad,
                  child: const Text('Clear', style: TextStyle(fontSize: 11)),
                ),
                const SizedBox(width: 4),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFECFDF5),
                    foregroundColor: const Color(0xFF064E3B),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: () => widget.onInsert(' '),
                  child: const Text('Space', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  tooltip: 'Backspace',
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFEE2E2),
                    foregroundColor: const Color(0xFF991B1B),
                  ),
                  icon: const Icon(Icons.backspace_outlined, size: 16),
                  onPressed: widget.onBackspace,
                ),
                const Spacer(),
                const Text('Pen', style: TextStyle(fontSize: 10.5, color: Color(0xFF78716C))),
                SizedBox(
                  width: 68,
                  child: Slider(
                    value: _brushSize,
                    min: 2.5,
                    max: 11,
                    activeColor: _blackInk,
                    onChanged: (v) => setState(() => _brushSize = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Live Candidates Row Above Harakat
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: _candidates.isEmpty
                  ? const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Recognized word suggestions appear here',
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
                            side: BorderSide(
                              color: idx == 0 ? const Color(0xFF064E3B) : const Color(0xFFA7F3D0),
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  cand.arabi,
                                  textDirection: TextDirection.rtl,
                                  style: GoogleFonts.notoNaskhArabic(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF064E3B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(cand.hint, style: const TextStyle(fontSize: 10)),
                              ],
                            ),
                            onPressed: () => _commitText(cand.arabi, addSpace: cand.isWord),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 6),
            // Quick Harakat Row Directly Above Expanded Canvas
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
                          padding: const EdgeInsets.symmetric(vertical: 3),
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
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF78350F),
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                m.$3,
                                style: const TextStyle(fontSize: 8.5, color: Color(0xFFB45309)),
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
            // Expanded Black-Ink Writing Canvas
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 240),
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
                        _lastInserted = '';
                        _strokes.add(Stroke(_blackInk, _brushSize, [e.localPosition], isDot: true));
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
                      _runRecognition();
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
                              'Write Arabi-Malayalam words right-to-left (→ ←)',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFFA8A29E), fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HandwritingPainter extends CustomPainter {
  final List<Stroke> strokes;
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
          ..color = const Color(0xFF111827)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(s.points.first, max(s.width * 0.75, 3.8), dotPaint);
        continue;
      }

      final paint = Paint()
        ..color = const Color(0xFF111827)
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
