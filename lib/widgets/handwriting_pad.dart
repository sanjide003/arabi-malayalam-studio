import 'dart:async';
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
  final List<Stroke> _strokes = [];
  Color _inkColor = const Color(0xFF064E3B);
  double _brushSize = 5.0;
  List<HandwritingCandidate> _candidates = [];
  String _primaryWord = '';
  bool _autoCommitPending = false;
  String _lastAutoTyped = '';
  int? _activePointer;
  Timer? _autoCommitTimer;

  static const Duration _autoCommitDelay = Duration(milliseconds: 1400);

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

  @override
  void dispose() {
    _autoCommitTimer?.cancel();
    super.dispose();
  }

  void _cancelAutoCommit() {
    _autoCommitTimer?.cancel();
    _autoCommitTimer = null;
    if (_autoCommitPending) {
      setState(() => _autoCommitPending = false);
    }
  }

  void _clearPad() {
    _autoCommitTimer?.cancel();
    _autoCommitTimer = null;
    setState(() {
      _strokes.clear();
      _candidates = [];
      _primaryWord = '';
      _autoCommitPending = false;
    });
  }

  void _commitText(String text, {bool addSpace = false}) {
    if (text.isEmpty) return;
    widget.onInsert(addSpace ? '$text ' : text);
    setState(() => _lastAutoTyped = text);
    _clearPad();
  }

  void _runRecognition({required bool scheduleAutoCommit}) {
    _autoCommitTimer?.cancel();
    _autoCommitTimer = null;

    if (_strokes.isEmpty) {
      setState(() {
        _candidates = [];
        _primaryWord = '';
        _autoCommitPending = false;
      });
      return;
    }

    final result = HandwritingWordRecognizer.recognizeWord(_strokes);
    setState(() {
      _candidates = result.candidates;
      _primaryWord = result.primaryWord;
      _autoCommitPending = scheduleAutoCommit && result.primaryWord.isNotEmpty;
    });

    if (scheduleAutoCommit && result.primaryWord.isNotEmpty) {
      final word = result.primaryWord;
      final isMultiGlyph = result.glyphCount >= 2;
      _autoCommitTimer = Timer(_autoCommitDelay, () {
        if (!mounted) return;
        _commitText(word, addSpace: isMultiGlyph);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _autoCommitPending && _primaryWord.isNotEmpty
        ? 'Auto-typing "$_primaryWord"...'
        : _lastAutoTyped.isNotEmpty
            ? 'Typed "$_lastAutoTyped" — write next word'
            : 'Write words right-to-left · Auto-types on pause';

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
                        style: const TextStyle(fontSize: 11, color: Color(0xFF78716C)),
                      ),
                    ],
                  ),
                ),
                if (_primaryWord.isNotEmpty) ...[
                  FilledButton.icon(
                    onPressed: () => _commitText(
                      _primaryWord,
                      addSpace: _candidates.isNotEmpty && _candidates.first.isWord,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 32),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 14),
                    label: const Text('Insert', style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(width: 6),
                ],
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
                        'Write a full word or letter — tap a match or pause to auto-type',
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
                                    fontSize: 19,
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
                      _cancelAutoCommit();
                      _activePointer = e.pointer;
                      setState(() {
                        _lastAutoTyped = '';
                        _strokes.add(Stroke(_inkColor, _brushSize, [e.localPosition], isDot: true));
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
                      _runRecognition(scheduleAutoCommit: true);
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
                              'Write Arabi-Malayalam words right-to-left (→ ←) · Pause to auto-type',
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
                          setState(() => _strokes.removeLast());
                          _runRecognition(scheduleAutoCommit: _strokes.isNotEmpty);
                        },
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: _clearPad,
                  child: const Text('Clear', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 4),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: () {
                    if (_primaryWord.isNotEmpty) {
                      _commitText(_primaryWord, addSpace: true);
                    } else {
                      widget.onInsert(' ');
                    }
                  },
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
